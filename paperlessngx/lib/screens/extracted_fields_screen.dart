import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extracted_fields.dart';

class ExtractedFieldsScreen extends StatelessWidget {
  final ExtractedFields fields;

  const ExtractedFieldsScreen({
    super.key,
    required this.fields,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campos Extraídos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _copyAllFields(context),
            tooltip: 'Copiar todos los campos',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'Información Extraída',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Se encontraron ${fields.filledFields.length} campos en el documento',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Campos extraídos
            if (fields.hasAnyField) ...[
              _buildFieldCard(
                context,
                'Total',
                fields.total,
                Icons.attach_money,
                Colors.green,
              ),
              _buildFieldCard(
                context,
                'Cliente',
                fields.cliente,
                Icons.person,
                Colors.blue,
              ),
              _buildFieldCard(
                context,
                'NIT',
                fields.nit,
                Icons.badge,
                Colors.orange,
              ),
              _buildFieldCard(
                context,
                'Fecha',
                fields.fecha,
                Icons.calendar_today,
                Colors.purple,
              ),
              _buildFieldCard(
                context,
                'Número de Factura',
                fields.numeroFactura,
                Icons.receipt,
                Colors.red,
              ),
              _buildFieldCard(
                context,
                'Dirección',
                fields.direccion,
                Icons.location_on,
                Colors.teal,
              ),
              _buildFieldCard(
                context,
                'Teléfono',
                fields.telefono,
                Icons.phone,
                Colors.indigo,
              ),
              _buildFieldCard(
                context,
                'Email',
                fields.email,
                Icons.email,
                Colors.pink,
              ),
            ] else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No se encontraron campos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No se pudieron extraer campos específicos del documento',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Botones de acción
            if (fields.hasAnyField) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyAllFields(context),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copiar Todo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _exportFields(context),
                      icon: const Icon(Icons.download),
                      label: const Text('Exportar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFieldCard(
    BuildContext context,
    String label,
    String? value,
    IconData icon,
    Color color,
  ) {
    if (value == null || value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          onPressed: () => _copyField(context, label, value),
          tooltip: 'Copiar $label',
        ),
        onTap: () => _copyField(context, label, value),
      ),
    );
  }

  void _copyField(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copiado: $value'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyAllFields(BuildContext context) {
    final allFields = fields.filledFields.join('\n');
    Clipboard.setData(ClipboardData(text: allFields));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Todos los campos copiados'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportFields(BuildContext context) {
    // Implementar exportación (JSON, CSV, etc.)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidad de exportación en desarrollo'),
      ),
    );
  }
}
