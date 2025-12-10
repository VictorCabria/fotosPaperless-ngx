class Document {
  final int? id;
  final String title;
  final String content;
  final String? filePath;
  final String? mimeType;
  final String? checksum;
  final DateTime? created;
  final DateTime? modified;
  final List<int>? tags;
  final int? correspondent;
  final int? documentType;
  final int? storagePath;
  final String? archiveSerialNumber;
  final String? originalFileName;
  final String? archivedFileName;

  Document({
    this.id,
    required this.title,
    required this.content,
    this.filePath,
    this.mimeType,
    this.checksum,
    this.created,
    this.modified,
    this.tags,
    this.correspondent,
    this.documentType,
    this.storagePath,
    this.archiveSerialNumber,
    this.originalFileName,
    this.archivedFileName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'file_path': filePath,
      'mime_type': mimeType,
      'checksum': checksum,
      'created': created?.toIso8601String(),
      'modified': modified?.toIso8601String(),
      'tags': tags,
      'correspondent': correspondent,
      'document_type': documentType,
      'storage_path': storagePath,
      'archive_serial_number': archiveSerialNumber,
      'original_filename': originalFileName,
      'archived_filename': archivedFileName,
    };
  }

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      filePath: json['file_path'],
      mimeType: json['mime_type'],
      checksum: json['checksum'],
      created: json['created'] != null ? DateTime.parse(json['created']) : null,
      modified: json['modified'] != null ? DateTime.parse(json['modified']) : null,
      tags: json['tags']?.cast<int>(),
      correspondent: json['correspondent'],
      documentType: json['document_type'],
      storagePath: json['storage_path'],
      archiveSerialNumber: json['archive_serial_number'],
      originalFileName: json['original_filename'],
      archivedFileName: json['archived_filename'],
    );
  }

  Document copyWith({
    int? id,
    String? title,
    String? content,
    String? filePath,
    String? mimeType,
    String? checksum,
    DateTime? created,
    DateTime? modified,
    List<int>? tags,
    int? correspondent,
    int? documentType,
    int? storagePath,
    String? archiveSerialNumber,
    String? originalFileName,
    String? archivedFileName,
  }) {
    return Document(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType ?? this.mimeType,
      checksum: checksum ?? this.checksum,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      tags: tags ?? this.tags,
      correspondent: correspondent ?? this.correspondent,
      documentType: documentType ?? this.documentType,
      storagePath: storagePath ?? this.storagePath,
      archiveSerialNumber: archiveSerialNumber ?? this.archiveSerialNumber,
      originalFileName: originalFileName ?? this.originalFileName,
      archivedFileName: archivedFileName ?? this.archivedFileName,
    );
  }
}
