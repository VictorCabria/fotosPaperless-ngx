import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import '../models/paperless_config.dart';
import '../models/document.dart';

class PaperlessService {
  late Dio _dio;
  PaperlessConfig? _config;

  PaperlessService() {
    _dio = Dio();
  }

  void configure(PaperlessConfig config) {
    _config = config;
    
    // Configurar autenticación básica
    String credentials = base64Encode(utf8.encode('${config.username}:${config.password}'));
    
    _dio.options = BaseOptions(
      baseUrl: config.serverUrl,
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    );
  }

  Future<bool> testConnection() async {
    if (_config == null) {
      print('Error: Configuración de Paperless-ngx no encontrada');
      return false;
    }
    
    try {
      print('Probando conexión a: ${_config!.serverUrl}/api/');
      final response = await _dio.get('/api/');
      print('Respuesta de conexión: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('Error de conexión: $e');
      if (e is DioException) {
        print('DioException details:');
        print('  Type: ${e.type}');
        print('  Message: ${e.message}');
        print('  Response: ${e.response?.data}');
        print('  Status Code: ${e.response?.statusCode}');
      }
      return false;
    }
  }

  Future<String?> getToken() async {
    if (_config == null) return null;
    
    try {
      final response = await _dio.post('/api/token/', data: {
        'username': _config!.username,
        'password': _config!.password,
      });
      
      if (response.statusCode == 200) {
        return response.data['token'];
      }
    } catch (e) {
      print('Error getting token: $e');
    }
    return null;
  }

  Future<Document?> uploadDocument({
    required File file,
    String? title,
    String? content,
    List<int>? tags,
    int? correspondent,
    int? documentType,
    int? storagePath,
  }) async {
    if (_config == null) {
      print('Error: Configuración de Paperless-ngx no encontrada');
      return null;
    }

    try {
      // Verificar que el archivo existe
      if (!await file.exists()) {
        print('Error: El archivo no existe: ${file.path}');
        return null;
      }

      // Obtener el tipo MIME del archivo
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      print('Subiendo archivo: ${file.path} (${mimeType})');
      
      // Crear FormData para la subida
      FormData formData = FormData.fromMap({
        'document': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
          contentType: DioMediaType.parse(mimeType),
        ),
        if (title != null) 'title': title,
        if (content != null) 'content': content,
        if (tags != null) 'tags': tags.join(','),
        if (correspondent != null) 'correspondent': correspondent,
        if (documentType != null) 'document_type': documentType,
        if (storagePath != null) 'storage_path': storagePath,
      });

      print('Enviando petición a: ${_config!.serverUrl}/api/documents/post_document/');
      final response = await _dio.post('/api/documents/post_document/', data: formData);
      
      print('Respuesta del servidor: ${response.statusCode}');
      print('Datos de respuesta: ${response.data}');
      print('Tipo de respuesta: ${response.data.runtimeType}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Documento subido exitosamente');
        // Si la respuesta es un UUID (string), crear un documento básico
        if (response.data is String) {
          print('Respuesta es string UUID: ${response.data}');
          return Document(
            id: 0, // ID temporal, se actualizará cuando se obtenga el documento completo
            title: title ?? 'Documento subido',
            content: '', // Se obtendrá después del procesamiento OCR
            created: DateTime.now(),
            modified: DateTime.now(),
            archiveSerialNumber: null,
            originalFileName: file.path.split('/').last,
            archivedFileName: response.data,
            mimeType: mimeType,
            checksum: '',
            storagePath: null,
            correspondent: null,
            documentType: null,
            tags: [],
          );
        } else {
          print('Respuesta es objeto JSON: ${response.data}');
          return Document.fromJson(response.data);
        }
      } else {
        print('Error del servidor: ${response.statusCode} - ${response.data}');
      }
    } catch (e) {
      print('Error uploading document: $e');
      if (e is DioException) {
        print('DioException details:');
        print('  Type: ${e.type}');
        print('  Message: ${e.message}');
        print('  Response: ${e.response?.data}');
        print('  Status Code: ${e.response?.statusCode}');
      }
    }
    return null;
  }

  Future<List<Document>> getDocuments({
    int page = 1,
    int pageSize = 25,
    String? search,
    List<int>? tags,
    int? correspondent,
    int? documentType,
  }) async {
    if (_config == null) return [];

    try {
      Map<String, dynamic> queryParams = {
        'page': page,
        'page_size': pageSize,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (tags != null && tags.isNotEmpty) {
        queryParams['tags__id__in'] = tags.join(',');
      }
      if (correspondent != null) {
        queryParams['correspondent'] = correspondent;
      }
      if (documentType != null) {
        queryParams['document_type'] = documentType;
      }

      final response = await _dio.get('/api/documents/', queryParameters: queryParams);
      
      if (response.statusCode == 200) {
        List<dynamic> results = response.data['results'] ?? [];
        return results.map((json) => Document.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error getting documents: $e');
    }
    return [];
  }

  Future<Document?> getDocument(int id) async {
    if (_config == null) return null;

    try {
      final response = await _dio.get('/api/documents/$id/');
      
      if (response.statusCode == 200) {
        return Document.fromJson(response.data);
      }
    } catch (e) {
      print('Error getting document: $e');
    }
    return null;
  }

  Future<Document?> getDocumentByUuid(String uuid) async {
    if (_config == null) return null;

    try {
      print('Buscando documento por UUID: $uuid');
      
      // Primero intentar buscar por UUID
      var response = await _dio.get('/api/documents/', queryParameters: {
        'search': uuid,
      });
      
      if (response.statusCode == 200) {
        final results = response.data['results'] as List?;
        print('Resultados de búsqueda por UUID: ${results?.length ?? 0} documentos encontrados');
        if (results != null && results.isNotEmpty) {
          final document = Document.fromJson(results.first);
          print('Documento encontrado por UUID - ID: ${document.id}, Título: ${document.title}, Contenido: ${document.content.length} caracteres');
          return document;
        }
      }
      
      // Si no se encuentra por UUID, buscar los documentos más recientes
      print('No se encontró por UUID, buscando documentos recientes...');
      response = await _dio.get('/api/documents/', queryParameters: {
        'ordering': '-created', // Ordenar por fecha de creación descendente
        'page_size': 10, // Aumentar a 10 para tener más opciones
      });
      
      if (response.statusCode == 200) {
        final results = response.data['results'] as List?;
        print('Documentos recientes encontrados: ${results?.length ?? 0}');
        if (results != null && results.isNotEmpty) {
          // Buscar el documento más reciente que tenga contenido OCR significativo
          for (final docData in results) {
            final document = Document.fromJson(docData);
            if (document.content.isNotEmpty && document.content.length > 50) { // Contenido significativo
              print('Documento reciente con OCR encontrado - ID: ${document.id}, Título: ${document.title}, Contenido: ${document.content.length} caracteres');
              print('Primeros 200 caracteres: ${document.content.substring(0, document.content.length > 200 ? 200 : document.content.length)}...');
              return document;
            }
          }
          print('No se encontraron documentos recientes con contenido OCR significativo');
        }
      } else {
        print('Error en búsqueda de documentos recientes: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting document by UUID: $e');
    }
    return null;
  }

  Future<bool> deleteDocument(int id) async {
    if (_config == null) return false;

    try {
      final response = await _dio.delete('/api/documents/$id/');
      return response.statusCode == 204;
    } catch (e) {
      print('Error deleting document: $e');
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getTags() async {
    if (_config == null) return [];

    try {
      final response = await _dio.get('/api/tags/');
      
      if (response.statusCode == 200) {
        List<dynamic> results = response.data['results'] ?? [];
        return results.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error getting tags: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getCorrespondents() async {
    if (_config == null) return [];

    try {
      final response = await _dio.get('/api/correspondents/');
      
      if (response.statusCode == 200) {
        List<dynamic> results = response.data['results'] ?? [];
        return results.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error getting correspondents: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getDocumentTypes() async {
    if (_config == null) return [];

    try {
      final response = await _dio.get('/api/document_types/');
      
      if (response.statusCode == 200) {
        List<dynamic> results = response.data['results'] ?? [];
        return results.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error getting document types: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getStoragePaths() async {
    if (_config == null) return [];

    try {
      final response = await _dio.get('/api/storage_paths/');
      
      if (response.statusCode == 200) {
        List<dynamic> results = response.data['results'] ?? [];
        return results.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error getting storage paths: $e');
    }
    return [];
  }

  Future<String?> downloadDocument(int id) async {
    if (_config == null) return null;

    try {
      final response = await _dio.get('/api/documents/$id/download/');
      
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print('Error downloading document: $e');
    }
    return null;
  }

  Future<String?> getDocumentThumbnail(int id) async {
    if (_config == null) return null;

    try {
      final response = await _dio.get('/api/documents/$id/thumb/');
      
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print('Error getting document thumbnail: $e');
    }
    return null;
  }
}
