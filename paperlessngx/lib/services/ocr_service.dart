import 'dart:io';
import 'package:image/image.dart' as img;
import '../models/ocr_result.dart';
import '../models/extracted_fields.dart';

class OCRService {
  // Este servicio manejará la comunicación con Paperless-ngx para OCR
  // Paperless-ngx tiene OCR integrado, así que principalmente procesaremos
  // las imágenes antes de enviarlas

  /// Procesa una imagen para optimizar el OCR
  /// Paperless-ngx maneja el OCR internamente, pero podemos preprocesar
  Future<File?> preprocessImageForOCR(File imageFile) async {
    try {
      // Leer la imagen
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      // Convertir a escala de grises para mejor OCR
      final grayscale = img.grayscale(image);
      
      // Aumentar el contraste
      final contrasted = img.contrast(grayscale, contrast: 1.2);

      // Redimensionar si es muy grande (mantener proporción)
      img.Image resized = contrasted;
      if (image.width > 2000 || image.height > 2000) {
        final ratio = 2000 / (image.width > image.height ? image.width : image.height);
        resized = img.copyResize(
          contrasted,
          width: (image.width * ratio).round(),
          height: (image.height * ratio).round(),
        );
      }

      // Guardar la imagen procesada
      final processedBytes = img.encodePng(resized);
      final processedFile = File('${imageFile.path}_processed.png');
      await processedFile.writeAsBytes(processedBytes);
      
      return processedFile;
    } catch (e) {
      print('Error processing image: $e');
      return null;
    }
  }

  /// Crea un resultado OCR simulado basado en la respuesta de Paperless-ngx
  /// En una implementación real, esto vendría del análisis de Paperless-ngx
  OCRResult createOCRResultFromPaperless({
    required String extractedText,
    required String imagePath,
    double confidence = 0.85,
  }) {
    return OCRResult(
      extractedText: extractedText,
      confidence: confidence,
      blocks: _parseTextToBlocks(extractedText),
      imagePath: imagePath,
      timestamp: DateTime.now(),
    );
  }

  /// Extrae campos específicos del texto OCR
  ExtractedFields extractFields(String text) {
    return ExtractedFields(
      total: _extractTotal(text),
      cliente: _extractCliente(text),
      nit: _extractNIT(text),
      fecha: _extractFecha(text),
      numeroFactura: _extractNumeroFactura(text),
      direccion: _extractDireccion(text),
      telefono: _extractTelefono(text),
      email: _extractEmail(text),
    );
  }

  /// Extrae el total de la factura
  String? _extractTotal(String text) {
    // Patrones para encontrar totales
    final patterns = [
      // Patrones específicos para el formato del recibo KFC
      RegExp(r'Total[:\s]*\$?[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'total[:\s]*\$?[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'amount[:\s]*\$?[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'suma[:\s]*\$?[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'valor[:\s]*\$?[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'\$[\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      // Patrones adicionales para diferentes formatos
      RegExp(r'([0-9,]+\.?[0-9]*)[\s]*\$', caseSensitive: false),
      RegExp(r'([0-9,]+\.?[0-9]*)[\s]*pesos?', caseSensitive: false),
      RegExp(r'([0-9,]+\.?[0-9]*)[\s]*cop', caseSensitive: false),
      // Patrones específicos para el texto que obtuviste
      RegExp(r'papa[:\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      RegExp(r'([0-9,]+\.?[0-9]*)[\s]*papa', caseSensitive: false),
      RegExp(r'subtotal[:\s]*[=:\s]*([0-9,]+\.?[0-9]*)', caseSensitive: false),
      // Buscar cualquier número que parezca un monto (más específico)
      RegExp(r'([0-9]{1,2}(?:\.[0-9]{2})?)', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final total = match.group(1)?.replaceAll(',', '');
        if (total != null && double.tryParse(total) != null) {
          return total;
        }
      }
    }
    return null;
  }

  /// Extrae el nombre del cliente
  String? _extractCliente(String text) {
    final patterns = [
      // Patrones específicos para el formato del recibo KFC
      RegExp(r'Atendido por[:\s]*([A-Za-záéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'Cliente[:\s]*([A-Za-záéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      // Patrones genéricos
      RegExp(r'cliente[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'customer[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'comprador[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'señor[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      // Patrones específicos para el texto que obtuviste
      RegExp(r'do por[:\s]*([A-Za-záéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'por[:\s]*([A-Za-záéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      RegExp(r'de[:\s]*([A-Za-záéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      // Buscar nombres de empresas o personas en mayúsculas
      RegExp(r'([A-Z]{2,}[A-Za-záéíóúÁÉÍÓÚñÑ\s]{2,})', caseSensitive: false),
      // Patrones específicos para el texto actual
      RegExp(r'([A-Za-záéíóúÁÉÍÓÚñÑ]{3,})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final cliente = match.group(1)?.trim();
        if (cliente != null && cliente.length > 2 && cliente.length < 50) {
          // Filtrar palabras que no son nombres
          if (!cliente.toLowerCase().contains('descuento') && 
              !cliente.toLowerCase().contains('subtotal') &&
              !cliente.toLowerCase().contains('iva') &&
              !cliente.toLowerCase().contains('total')) {
            return cliente;
          }
        }
      }
    }
    return null;
  }

  /// Extrae el NIT
  String? _extractNIT(String text) {
    final patterns = [
      // Patrones específicos para el formato del recibo KFC
      RegExp(r'NIT/CC[:\s]*([0-9\-\.]+)', caseSensitive: false),
      RegExp(r'NIT[:\s]*([0-9\-\.]+)', caseSensitive: false),
      RegExp(r'CC[:\s]*([0-9\-\.]+)', caseSensitive: false),
      // Patrones genéricos
      RegExp(r'nit[:\s]*([0-9\-\.]+)', caseSensitive: false),
      RegExp(r'cédula[:\s]*([0-9\-\.]+)', caseSensitive: false),
      RegExp(r'identificación[:\s]*([0-9\-\.]+)', caseSensitive: false),
      RegExp(r'id[:\s]*([0-9\-\.]+)', caseSensitive: false),
      // Buscar cualquier secuencia de números que parezca un NIT
      RegExp(r'([0-9]{7,15})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final nit = match.group(1)?.replaceAll(RegExp(r'[^\d]'), '');
        if (nit != null && nit.length >= 7 && nit.length <= 15) {
          return nit;
        }
      }
    }
    return null;
  }

  /// Extrae la fecha
  String? _extractFecha(String text) {
    final patterns = [
      RegExp(r'fecha[:\s]*([0-9]{1,2}[\/\-\.][0-9]{1,2}[\/\-\.][0-9]{2,4})', caseSensitive: false),
      RegExp(r'date[:\s]*([0-9]{1,2}[\/\-\.][0-9]{1,2}[\/\-\.][0-9]{2,4})', caseSensitive: false),
      RegExp(r'([0-9]{1,2}[\/\-\.][0-9]{1,2}[\/\-\.][0-9]{2,4})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  /// Extrae el número de factura
  String? _extractNumeroFactura(String text) {
    final patterns = [
      RegExp(r'factura[:\s]*([0-9\-]+)', caseSensitive: false),
      RegExp(r'invoice[:\s]*([0-9\-]+)', caseSensitive: false),
      RegExp(r'no[:\s]*([0-9\-]+)', caseSensitive: false),
      RegExp(r'número[:\s]*([0-9\-]+)', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  /// Extrae la dirección
  String? _extractDireccion(String text) {
    final patterns = [
      RegExp(r'dirección[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ0-9\s\#\-\.]+)', caseSensitive: false),
      RegExp(r'address[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ0-9\s\#\-\.]+)', caseSensitive: false),
      RegExp(r'dir[:\s]*([a-zA-ZáéíóúÁÉÍÓÚñÑ0-9\s\#\-\.]+)', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final direccion = match.group(1)?.trim();
        if (direccion != null && direccion.length > 5 && direccion.length < 100) {
          return direccion;
        }
      }
    }
    return null;
  }

  /// Extrae el teléfono
  String? _extractTelefono(String text) {
    final patterns = [
      RegExp(r'tel[éf]fono[:\s]*([0-9\-\s\+\(\)]+)', caseSensitive: false),
      RegExp(r'phone[:\s]*([0-9\-\s\+\(\)]+)', caseSensitive: false),
      RegExp(r'celular[:\s]*([0-9\-\s\+\(\)]+)', caseSensitive: false),
      RegExp(r'([0-9]{3}[\-\s]?[0-9]{3}[\-\s]?[0-9]{4})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final telefono = match.group(1)?.replaceAll(RegExp(r'[^\d]'), '');
        if (telefono != null && telefono.length >= 7 && telefono.length <= 15) {
          return telefono;
        }
      }
    }
    return null;
  }

  /// Extrae el email
  String? _extractEmail(String text) {
    final pattern = RegExp(r'([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})');
    final match = pattern.firstMatch(text);
    return match?.group(1);
  }

  /// Parsea el texto extraído en bloques para mostrar en la UI
  List<TextBlock> _parseTextToBlocks(String text) {
    if (text.isEmpty) return [];

    final lines = text.split('\n');
    final blocks = <TextBlock>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isNotEmpty) {
        final block = TextBlock(
          text: line,
          lines: [
            TextLine(
              text: line,
              elements: [
                TextElement(
                  text: line,
                  boundingBox: BoundingBox(
                    left: 0.0,
                    top: i * 20.0,
                    right: line.length * 10.0,
                    bottom: (i + 1) * 20.0,
                  ),
                ),
              ],
              boundingBox: BoundingBox(
                left: 0.0,
                top: i * 20.0,
                right: line.length * 10.0,
                bottom: (i + 1) * 20.0,
              ),
            ),
          ],
          boundingBox: BoundingBox(
            left: 0.0,
            top: i * 20.0,
            right: line.length * 10.0,
            bottom: (i + 1) * 20.0,
          ),
        );
        blocks.add(block);
      }
    }

    return blocks;
  }

  /// Valida si una imagen es adecuada para OCR
  bool isImageSuitableForOCR(File imageFile) {
    // Verificar tamaño del archivo (no más de 10MB)
    final fileSize = imageFile.lengthSync();
    if (fileSize > 10 * 1024 * 1024) return false;

    // Verificar extensión
    final extension = imageFile.path.toLowerCase().split('.').last;
    final supportedFormats = ['jpg', 'jpeg', 'png', 'tiff', 'bmp'];
    return supportedFormats.contains(extension);
  }

  /// Obtiene información básica de la imagen
  Future<Map<String, dynamic>?> getImageInfo(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      return {
        'width': image.width,
        'height': image.height,
        'size': bytes.length,
        'format': imageFile.path.split('.').last.toLowerCase(),
      };
    } catch (e) {
      print('Error getting image info: $e');
      return null;
    }
  }
}
