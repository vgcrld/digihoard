class StorageContainer {
  final String id;
  String name;
  String? parentId;
  final DateTime createdAt;

  StorageContainer({
    required this.id,
    required this.name,
    this.parentId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get fullPath {
    return name;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parentId': parentId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StorageContainer.fromJson(Map<String, dynamic> json) => StorageContainer(
        id: json['id'],
        name: json['name'],
        parentId: json['parentId'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class DetectedItem {
  final String id;
  String name;
  final double x;
  final double y;
  final double width;
  final double height;
  final double confidence;
  bool isRemoved;

  DetectedItem({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.confidence = 0.9,
    this.isRemoved = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'confidence': confidence,
        'isRemoved': isRemoved,
      };

  factory DetectedItem.fromJson(Map<String, dynamic> json) => DetectedItem(
        id: json['id'],
        name: json['name'],
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.9,
        isRemoved: json['isRemoved'] ?? false,
      );
}

class StoredBag {
  final String id;
  final String containerId;
  final String imageData;
  final List<DetectedItem> items;
  final DateTime capturedAt;
  String? notes;

  StoredBag({
    required this.id,
    required this.containerId,
    required this.imageData,
    required this.items,
    DateTime? capturedAt,
    this.notes,
  }) : capturedAt = capturedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'containerId': containerId,
        'imageData': imageData,
        'items': items.map((i) => i.toJson()).toList(),
        'capturedAt': capturedAt.toIso8601String(),
        'notes': notes,
      };

  factory StoredBag.fromJson(Map<String, dynamic> json) => StoredBag(
        id: json['id'],
        containerId: json['containerId'],
        imageData: json['imageData'],
        items: (json['items'] as List)
            .map((i) => DetectedItem.fromJson(i))
            .toList(),
        capturedAt: DateTime.parse(json['capturedAt']),
        notes: json['notes'],
      );
}

class SearchResult {
  final DetectedItem item;
  final StoredBag bag;
  final StorageContainer container;

  SearchResult({
    required this.item,
    required this.bag,
    required this.container,
  });
}
