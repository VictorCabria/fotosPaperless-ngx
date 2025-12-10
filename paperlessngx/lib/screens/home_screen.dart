import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/app_provider.dart';
import '../widgets/image_preview_widget.dart';
import 'config_screen.dart';
import 'documents_screen.dart';
import 'ocr_result_screen.dart';
import 'extracted_fields_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paperless-ngx OCR'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _navigateToConfig(),
          ),
          IconButton(
            icon: const Icon(Icons.folder),
            onPressed: () => _navigateToDocuments(),
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (!provider.isConfigured) {
            return _buildNotConfiguredView();
          }

          return Stack(
            children: [
              _buildMainContent(provider),
              if (provider.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Procesando imagen...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (!provider.isConfigured) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton(
            onPressed: () => _showImageSourceDialog(),
            tooltip: 'Tomar foto o seleccionar imagen',
            child: const Icon(Icons.camera_alt),
          );
        },
      ),
    );
  }

  Widget _buildNotConfiguredView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.settings,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            const Text(
              'Configuración Requerida',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Para usar la aplicación, primero necesitas configurar la conexión con tu servidor Paperless-ngx.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navigateToConfig(),
              icon: const Icon(Icons.settings),
              label: const Text('Configurar'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(AppProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Estado de conexión
          _buildConnectionStatus(provider),
          
          const SizedBox(height: 24),
          
          // Imagen seleccionada
          if (provider.selectedImage != null) ...[
            ImagePreviewWidget(
              imageFile: provider.selectedImage!,
              onRemove: () => provider.clearSelectedImage(),
              onProcess: () => _showUploadDialog(provider),
            ),
            const SizedBox(height: 24),
          ],
          
          // Resultado OCR
          if (provider.currentOCRResult != null) ...[
            _buildOCRResultCard(provider.currentOCRResult!),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToOCRResult(),
                    icon: const Icon(Icons.visibility),
                    label: const Text('Ver Texto'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToExtractedFields(provider.currentOCRResult!),
                    icon: const Icon(Icons.analytics),
                    label: const Text('Ver Campos'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          
          // Documentos recientes
          _buildRecentDocuments(provider),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus(AppProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              provider.isConfigured ? Icons.check_circle : Icons.error,
              color: provider.isConfigured ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.isConfigured ? 'Conectado' : 'No configurado',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (provider.isConfigured && provider.config != null)
                    Text(
                      'Servidor: ${provider.config!.serverUrl}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
            if (provider.isConfigured)
              TextButton(
                onPressed: () => _testConnection(provider),
                child: const Text('Probar'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOCRResultCard(ocrResult) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Último Resultado OCR',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ocrResult.extractedText.length > 100
                  ? '${ocrResult.extractedText.substring(0, 100)}...'
                  : ocrResult.extractedText,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Confianza: ${(ocrResult.confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDocuments(AppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Documentos Recientes',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToDocuments(),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.documents.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'No hay documentos recientes',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          ...provider.documents.take(3).map((doc) => Card(
            child: ListTile(
              title: Text(doc.title),
              subtitle: Text(
                doc.content.length > 50
                    ? '${doc.content.substring(0, 50)}...'
                    : doc.content,
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _navigateToDocuments(),
            ),
          )),
      ],
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      // Solicitar permisos
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        if (!cameraStatus.isGranted) {
          _showErrorSnackBar('Permisos de cámara denegados');
          return;
        }
      } else {
        final photosStatus = await Permission.photos.request();
        if (!photosStatus.isGranted) {
          _showErrorSnackBar('Permisos de galería denegados');
          return;
        }
      }

      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        final provider = Provider.of<AppProvider>(context, listen: false);
        provider.selectImage(File(image.path));
      }
    } catch (e) {
      _showErrorSnackBar('Error seleccionando imagen: $e');
    }
  }

  void _showUploadDialog(AppProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Subir Foto'),
        content: const Text('¿Deseas subir esta foto a Paperless-ngx para procesamiento OCR?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              // Usar un delay para asegurar que el contexto esté disponible
              await Future.delayed(const Duration(milliseconds: 300));
              final success = await provider.processAndUploadImage();
              // Usar un delay adicional antes de mostrar el resultado
              await Future.delayed(const Duration(milliseconds: 100));
              _showUploadResult(success, provider.error);
            },
            child: const Text('Subir'),
          ),
        ],
      ),
    );
  }

  void _showUploadResult(bool success, String? error) {
    // Verificar múltiples veces que el widget esté montado
    if (!mounted) return;
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
              ? 'Foto subida exitosamente' 
              : 'Error subiendo foto: ${error ?? "Error desconocido"}'),
          backgroundColor: success ? Colors.green : Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      // Si hay error, simplemente no mostrar el SnackBar
      print('Error mostrando SnackBar: $e');
    }
  }

  void _navigateToConfig() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ConfigScreen()),
    );
  }

  void _navigateToDocuments() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DocumentsScreen()),
    );
  }

  void _navigateToOCRResult() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OCRResultScreen()),
    );
  }

  void _navigateToExtractedFields(ocrResult) {
    if (ocrResult.extractedFields != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExtractedFieldsScreen(
            fields: ocrResult.extractedFields!,
          ),
        ),
      );
    }
  }

  Future<void> _testConnection(AppProvider provider) async {
    final success = await provider.testConnection();
    _showConnectionResult(success);
  }

  void _showConnectionResult(bool success) {
    if (!mounted) return;
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Conexión exitosa' : 'Error de conexión'),
          backgroundColor: success ? Colors.green : Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error mostrando SnackBar de conexión: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      print('Error mostrando SnackBar de error: $e');
    }
  }
}
