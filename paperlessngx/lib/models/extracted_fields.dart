class ExtractedFields {
  final String? total;
  final String? cliente;
  final String? nit;
  final String? fecha;
  final String? numeroFactura;
  final String? direccion;
  final String? telefono;
  final String? email;
  final Map<String, String> customFields;

  ExtractedFields({
    this.total,
    this.cliente,
    this.nit,
    this.fecha,
    this.numeroFactura,
    this.direccion,
    this.telefono,
    this.email,
    this.customFields = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'cliente': cliente,
      'nit': nit,
      'fecha': fecha,
      'numeroFactura': numeroFactura,
      'direccion': direccion,
      'telefono': telefono,
      'email': email,
      'customFields': customFields,
    };
  }

  factory ExtractedFields.fromJson(Map<String, dynamic> json) {
    return ExtractedFields(
      total: json['total'],
      cliente: json['cliente'],
      nit: json['nit'],
      fecha: json['fecha'],
      numeroFactura: json['numeroFactura'],
      direccion: json['direccion'],
      telefono: json['telefono'],
      email: json['email'],
      customFields: Map<String, String>.from(json['customFields'] ?? {}),
    );
  }

  ExtractedFields copyWith({
    String? total,
    String? cliente,
    String? nit,
    String? fecha,
    String? numeroFactura,
    String? direccion,
    String? telefono,
    String? email,
    Map<String, String>? customFields,
  }) {
    return ExtractedFields(
      total: total ?? this.total,
      cliente: cliente ?? this.cliente,
      nit: nit ?? this.nit,
      fecha: fecha ?? this.fecha,
      numeroFactura: numeroFactura ?? this.numeroFactura,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      customFields: customFields ?? this.customFields,
    );
  }

  List<String> get filledFields {
    return [
      if (total != null && total!.isNotEmpty) 'Total: $total',
      if (cliente != null && cliente!.isNotEmpty) 'Cliente: $cliente',
      if (nit != null && nit!.isNotEmpty) 'NIT: $nit',
      if (fecha != null && fecha!.isNotEmpty) 'Fecha: $fecha',
      if (numeroFactura != null && numeroFactura!.isNotEmpty) 'Factura: $numeroFactura',
      if (direccion != null && direccion!.isNotEmpty) 'Dirección: $direccion',
      if (telefono != null && telefono!.isNotEmpty) 'Teléfono: $telefono',
      if (email != null && email!.isNotEmpty) 'Email: $email',
    ];
  }

  bool get hasAnyField {
    return total != null || cliente != null || nit != null || 
           fecha != null || numeroFactura != null || 
           direccion != null || telefono != null || email != null;
  }
}
