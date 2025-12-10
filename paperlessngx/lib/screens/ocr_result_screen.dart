import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/ocr_result.dart';

class OCRResultScreen extends StatelessWidget {
  const OCRResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado OCR'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Consumer<AppProvider>(
            builder: (context, provider, child) {
              if (provider.currentOCRResult != null) {
                return IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToClipboard(context, provider.currentOCRResult!),
                  tooltip: 'Copiar texto',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final ocrResult = provider.currentOCRResult;
          
          if (ocrResult == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.text_fields, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay resultado OCR disponible',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con información del resultado
                _buildResultHeader(ocrResult, context),
                
                const SizedBox(height: 24),
                
                // Texto extraído
                _buildExtractedText(ocrResult, context),
                
                const SizedBox(height: 24),
                
                // Bloques de texto
                _buildTextBlocks(ocrResult, context),
                
                const SizedBox(height: 24),
                
                // Acciones
                _buildActionButtons(context, ocrResult),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultHeader(OCRResult ocrResult, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.text_fields, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Información del Resultado',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Confianza', '${(ocrResult.confidence * 100).toStringAsFixed(1)}%'),
            _buildInfoRow('Fecha', _formatDateTime(ocrResult.timestamp)),
            _buildInfoRow('Bloques de texto', '${ocrResult.blocks.length}'),
            _buildInfoRow('Caracteres', '${ocrResult.extractedText.length}'),
            if (ocrResult.imagePath != null)
              _buildInfoRow('Imagen', ocrResult.imagePath!.split('/').last),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtractedText(OCRResult ocrResult, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.article, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Texto Extraído',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToClipboard(context, ocrResult),
                  tooltip: 'Copiar texto',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SelectableText(
                ocrResult.extractedText,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextBlocks(OCRResult ocrResult, BuildContext context) {
    if (ocrResult.blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.view_list, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Bloques de Texto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...ocrResult.blocks.asMap().entries.map((entry) {
              final index = entry.key;
              final block = entry.value;
              return _buildTextBlock(index + 1, block);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextBlock(int index, TextBlock block) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue[600],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Bloque $index',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${block.lines.length} líneas',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            block.text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OCRResult ocrResult) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _copyToClipboard(context, ocrResult),
            icon: const Icon(Icons.copy),
            label: const Text('Copiar Texto'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _shareResult(context, ocrResult),
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
          ),
        ),
      ],
    );
  }

  void _copyToClipboard(BuildContext context, OCRResult ocrResult) {
    Clipboard.setData(ClipboardData(text: ocrResult.extractedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Texto copiado al portapapeles'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _shareResult(BuildContext context, OCRResult ocrResult) {
    // Implementar funcionalidad de compartir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidad de compartir en desarrollo'),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
