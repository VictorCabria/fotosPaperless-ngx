import 'extracted_fields.dart';

class OCRResult {
  final String extractedText;
  final double confidence;
  final List<TextBlock> blocks;
  final String? imagePath;
  final DateTime timestamp;
  final ExtractedFields? extractedFields;

  OCRResult({
    required this.extractedText,
    required this.confidence,
    required this.blocks,
    this.imagePath,
    required this.timestamp,
    this.extractedFields,
  });

  Map<String, dynamic> toJson() {
    return {
      'extractedText': extractedText,
      'confidence': confidence,
      'blocks': blocks.map((block) => block.toJson()).toList(),
      'imagePath': imagePath,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory OCRResult.fromJson(Map<String, dynamic> json) {
    return OCRResult(
      extractedText: json['extractedText'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      blocks: (json['blocks'] as List<dynamic>?)
          ?.map((block) => TextBlock.fromJson(block))
          .toList() ?? [],
      imagePath: json['imagePath'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class TextBlock {
  final String text;
  final List<TextLine> lines;
  final BoundingBox boundingBox;

  TextBlock({
    required this.text,
    required this.lines,
    required this.boundingBox,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'lines': lines.map((line) => line.toJson()).toList(),
      'boundingBox': boundingBox.toJson(),
    };
  }

  factory TextBlock.fromJson(Map<String, dynamic> json) {
    return TextBlock(
      text: json['text'] ?? '',
      lines: (json['lines'] as List<dynamic>?)
          ?.map((line) => TextLine.fromJson(line))
          .toList() ?? [],
      boundingBox: BoundingBox.fromJson(json['boundingBox'] ?? {}),
    );
  }
}

class TextLine {
  final String text;
  final List<TextElement> elements;
  final BoundingBox boundingBox;

  TextLine({
    required this.text,
    required this.elements,
    required this.boundingBox,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'elements': elements.map((element) => element.toJson()).toList(),
      'boundingBox': boundingBox.toJson(),
    };
  }

  factory TextLine.fromJson(Map<String, dynamic> json) {
    return TextLine(
      text: json['text'] ?? '',
      elements: (json['elements'] as List<dynamic>?)
          ?.map((element) => TextElement.fromJson(element))
          .toList() ?? [],
      boundingBox: BoundingBox.fromJson(json['boundingBox'] ?? {}),
    );
  }
}

class TextElement {
  final String text;
  final BoundingBox boundingBox;

  TextElement({
    required this.text,
    required this.boundingBox,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'boundingBox': boundingBox.toJson(),
    };
  }

  factory TextElement.fromJson(Map<String, dynamic> json) {
    return TextElement(
      text: json['text'] ?? '',
      boundingBox: BoundingBox.fromJson(json['boundingBox'] ?? {}),
    );
  }
}

class BoundingBox {
  final double left;
  final double top;
  final double right;
  final double bottom;

  BoundingBox({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  Map<String, dynamic> toJson() {
    return {
      'left': left,
      'top': top,
      'right': right,
      'bottom': bottom,
    };
  }

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      left: (json['left'] ?? 0.0).toDouble(),
      top: (json['top'] ?? 0.0).toDouble(),
      right: (json['right'] ?? 0.0).toDouble(),
      bottom: (json['bottom'] ?? 0.0).toDouble(),
    );
  }
}
