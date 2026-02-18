import 'dart:convert';
class ProcessingHistory {
  final int? id;
  final String timestamp;
  final String originalImagePath;
  final String originalImageThumbnail;
  final int originalImageSize;
  final String originalImageDimensions;
  final String processedImagePath;
  final String processedImageThumbnail;
  final int processedImageSize;
  final String processedImageDimensions;
  final String operations;
  final String summary;
  ProcessingHistory({
    this.id,
    required this.timestamp,
    required this.originalImagePath,
    required this.originalImageThumbnail,
    required this.originalImageSize,
    required this.originalImageDimensions,
    required this.processedImagePath,
    required this.processedImageThumbnail,
    required this.processedImageSize,
    required this.processedImageDimensions,
    required this.operations,
    required this.summary,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp,
      'original_image_path': originalImagePath,
      'original_image_thumbnail': originalImageThumbnail,
      'original_image_size': originalImageSize,
      'original_image_dimensions': originalImageDimensions,
      'processed_image_path': processedImagePath,
      'processed_image_thumbnail': processedImageThumbnail,
      'processed_image_size': processedImageSize,
      'processed_image_dimensions': processedImageDimensions,
      'operations': operations,
      'summary': summary,
    };
  }
  factory ProcessingHistory.fromMap(Map<String, dynamic> map) {
    return ProcessingHistory(
      id: map['id'] as int?,
      timestamp: map['timestamp'] as String,
      originalImagePath: map['original_image_path'] as String,
      originalImageThumbnail: map['original_image_thumbnail'] as String,
      originalImageSize: map['original_image_size'] as int,
      originalImageDimensions: map['original_image_dimensions'] as String,
      processedImagePath: map['processed_image_path'] as String,
      processedImageThumbnail: map['processed_image_thumbnail'] as String,
      processedImageSize: map['processed_image_size'] as int,
      processedImageDimensions: map['processed_image_dimensions'] as String,
      operations: map['operations'] as String,
      summary: map['summary'] as String,
    );
  }
  List<Map<String, dynamic>> get operationsList {
    return List<Map<String, dynamic>>.from(jsonDecode(operations));
  }
  ProcessingHistory copyWith({
    int? id,
    String? timestamp,
    String? originalImagePath,
    String? originalImageThumbnail,
    int? originalImageSize,
    String? originalImageDimensions,
    String? processedImagePath,
    String? processedImageThumbnail,
    int? processedImageSize,
    String? processedImageDimensions,
    String? operations,
    String? summary,
  }) {
    return ProcessingHistory(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      originalImageThumbnail:
          originalImageThumbnail ?? this.originalImageThumbnail,
      originalImageSize: originalImageSize ?? this.originalImageSize,
      originalImageDimensions:
          originalImageDimensions ?? this.originalImageDimensions,
      processedImagePath: processedImagePath ?? this.processedImagePath,
      processedImageThumbnail:
          processedImageThumbnail ?? this.processedImageThumbnail,
      processedImageSize: processedImageSize ?? this.processedImageSize,
      processedImageDimensions:
          processedImageDimensions ?? this.processedImageDimensions,
      operations: operations ?? this.operations,
      summary: summary ?? this.summary,
    );
  }
}
class Preset {
  final int? id;
  final String name;
  final String type;
  final String params;
  final String createdAt;
  Preset({
    this.id,
    required this.name,
    required this.type,
    required this.params,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'params': params,
      'created_at': createdAt,
    };
  }
  factory Preset.fromMap(Map<String, dynamic> map) {
    return Preset(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      params: map['params'] as String,
      createdAt: map['created_at'] as String,
    );
  }
  Map<String, dynamic> get paramsMap {
    return jsonDecode(params);
  }
  Preset copyWith({
    int? id,
    String? name,
    String? type,
    String? params,
    String? createdAt,
  }) {
    return Preset(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      params: params ?? this.params,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
enum OperationType {
  resize,
  crop,
  removeExif,
  colorPicker,
  colorPalette,
  quality,
  rotate,
  flip,
}
class Operation {
  final OperationType type;
  final Map<String, dynamic> params;
  Operation({
    required this.type,
    required this.params,
  });
  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'params': params,
    };
  }
  factory Operation.fromMap(Map<String, dynamic> map) {
    return Operation(
      type: OperationType.values
          .firstWhere((e) => e.name == map['type'] as String),
      params: map['params'] as Map<String, dynamic>,
    );
  }
}
enum PresetType {
  resize,
  crop,
  quality,
}
