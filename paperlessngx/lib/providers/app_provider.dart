import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/paperless_config.dart';
import '../models/document.dart';
import '../models/ocr_result.dart';
import '../services/paperless_service.dart';
import '../services/ocr_service.dart';

class AppProvider with ChangeNotifier {
  final PaperlessService _paperlessService = PaperlessService();
  final OCRService _ocrService = OCRService();
  
  PaperlessConfig? _config;
  List<Document> _documents = [];
  OCRResult? _currentOCRResult;
  File? _selectedImage;
  bool _isLoading = false;
  String? _error;

  // Getters
  PaperlessConfig? get config => _config;
  List<Document> get documents => _documents;
  OCRResult? get currentOCRResult => _currentOCRResult;
  File? get selectedImage => _selectedImage;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConfigured => _config != null;

  AppProvider() {
    _loadConfig();
  }

  /// Carga la configuración guardada
  Future<void> _loadConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configJson = prefs.getString('paperless_config');
      
      if (configJson != null) {
        final configMap = json.decode(configJson);
        _config = PaperlessConfig.fromJson(configMap);
        _paperlessService.configure(_config!);
        notifyListeners();
      }
    } catch (e) {
      print('Error loading config: $e');
    }
  }

  /// Guarda la configuración
  Future<void> saveConfig(PaperlessConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configJson = json.encode(config.toJson());
      await prefs.setString('paperless_config', configJson);
      
      _config = config;
      _paperlessService.configure(config);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Error guardando configuración: $e';
      notifyListeners();
    }
  }

  /// Prueba la conexión con Paperless-ngx
  Future<bool> testConnection() async {
    if (_config == null) return false;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _paperlessService.testConnection();
      if (!success) {
        _error = 'No se pudo conectar con el servidor';
      }
      return success;
    } catch (e) {
      _error = 'Error de conexión: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Selecciona una imagen para procesar
  void selectImage(File image) {
    _selectedImage = image;
    _currentOCRResult = null;
    _error = null;
    notifyListeners();
  }

  /// Procesa una imagen y sube a Paperless-ngx
  Future<bool> processAndUploadImage({
    String? title,
    List<int>? tags,
    int? correspondent,
    int? documentType,
    int? storagePath,
  }) async {
    if (_selectedImage == null || _config == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Verificar si la imagen es adecuada para OCR
      if (!_ocrService.isImageSuitableForOCR(_selectedImage!)) {
        _error = 'La imagen no es adecuada para OCR';
        return false;
      }

      // Usar la imagen original sin preprocesar para evitar fallos en Paperless-ngx
      final imageToUpload = _selectedImage!;

      // Subir a Paperless-ngx (el OCR se hace automáticamente)
      final document = await _paperlessService.uploadDocument(
        file: imageToUpload,
        title: title,
        tags: tags,
        correspondent: correspondent,
        documentType: documentType,
        storagePath: storagePath,
      );

      if (document != null) {
        // Si el documento se subió pero no tiene contenido OCR aún, esperar un poco
        String ocrContent = document.content;
        if (ocrContent.isEmpty) {
          print('Documento subido, esperando procesamiento OCR...');
          // Esperar más tiempo para que se procese el OCR
          await Future.delayed(const Duration(seconds: 15)); // Aumentar a 15 segundos
          
          // Buscar el documento más reciente con OCR significativo
          print('Buscando documento más reciente con OCR...');
          final recentDocuments = await _paperlessService.getDocuments(pageSize: 5);
          Document? bestDocument;
          
          for (final doc in recentDocuments) {
            if (doc.content.isNotEmpty && doc.content.length > 100) { // Contenido significativo
              bestDocument = doc;
              print('Documento con OCR encontrado - ID: ${doc.id}, Contenido: ${doc.content.length} caracteres');
              break;
            }
          }
          
          if (bestDocument != null) {
            ocrContent = bestDocument.content;
            print('Contenido OCR obtenido: ${ocrContent.length} caracteres');
            print('Primeros 200 caracteres: ${ocrContent.substring(0, ocrContent.length > 200 ? 200 : ocrContent.length)}...');
          } else {
            print('No se encontró documento con OCR significativo');
          }
        }
        
        // Extraer campos específicos del texto
        print('Extrayendo campos del texto OCR: "${ocrContent.substring(0, ocrContent.length > 100 ? 100 : ocrContent.length)}..."');
        final extractedFields = _ocrService.extractFields(ocrContent);
        print('Campos extraídos: Total=${extractedFields.total}, Cliente=${extractedFields.cliente}, NIT=${extractedFields.nit}');
        
        // Crear un resultado OCR con campos extraídos
        _currentOCRResult = _ocrService.createOCRResultFromPaperless(
          extractedText: ocrContent,
          imagePath: _selectedImage!.path,
        );
        
        // Agregar campos extraídos al resultado
        _currentOCRResult = OCRResult(
          extractedText: ocrContent,
          confidence: _currentOCRResult!.confidence,
          blocks: _currentOCRResult!.blocks,
          imagePath: _selectedImage!.path,
          timestamp: _currentOCRResult!.timestamp,
          extractedFields: extractedFields,
        );
        
        // Limpiar imagen seleccionada
        _selectedImage = null;
        return true;
      } else {
        _error = 'Error subiendo la imagen. Verifica la conexión y configuración del servidor.';
        return false;
      }
    } catch (e) {
      _error = 'Error procesando imagen: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtiene los documentos de Paperless-ngx
  Future<void> loadDocuments({
    int page = 1,
    String? search,
    List<int>? tags,
    int? correspondent,
    int? documentType,
  }) async {
    if (_config == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final documents = await _paperlessService.getDocuments(
        page: page,
        search: search,
        tags: tags,
        correspondent: correspondent,
        documentType: documentType,
      );
      
      _documents = documents;
    } catch (e) {
      _error = 'Error cargando documentos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtiene un documento específico
  Future<Document?> getDocument(int id) async {
    if (_config == null) return null;

    try {
      return await _paperlessService.getDocument(id);
    } catch (e) {
      _error = 'Error obteniendo documento: $e';
      return null;
    }
  }

  /// Elimina un documento
  Future<bool> deleteDocument(int id) async {
    if (_config == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _paperlessService.deleteDocument(id);
      if (success) {
        _documents.removeWhere((doc) => doc.id == id);
      }
      return success;
    } catch (e) {
      _error = 'Error eliminando documento: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Limpia el error actual
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Limpia el resultado OCR actual
  void clearOCRResult() {
    _currentOCRResult = null;
    notifyListeners();
  }

  /// Limpia la imagen seleccionada
  void clearSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }
}
