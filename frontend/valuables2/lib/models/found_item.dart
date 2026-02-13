class FoundItem {
  final String id;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final List<dynamic> securityQuestions;
  final DateTime dateFound;
  final String finder;
  final String imageUrl;
  final DateTime createdAt;
  final String flag;

  FoundItem({
    required this.id,
    required this.xCoord,
    required this.yCoord,
    required this.itemDescription,
    required this.itemType,
    required this.securityQuestions,
    required this.dateFound,
    required this.finder,
    required this.imageUrl,
    required this.createdAt,
    required this.flag,
  });

  factory FoundItem.fromJson(Map<String, dynamic> json) {
    return FoundItem(
      id: json['id'] ?? '',
      xCoord: (json['x_coord'] as num?)?.toDouble() ?? 0.0,
      yCoord: (json['y_coord'] as num?)?.toDouble() ?? 0.0,
      itemDescription: json['item_description'] ?? '',
      itemType: json['item_type'] ?? '',
      securityQuestions: json['security_questions'] ?? [],
      dateFound: DateTime.tryParse(json['date_found'] ?? '') ?? DateTime.now(),
      finder: json['finder'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      flag: json['flag'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x_coord': xCoord,
      'y_coord': yCoord,
      'item_description': itemDescription,
      'item_type': itemType,
      'security_questions': securityQuestions,
      'date_found': dateFound.toIso8601String().split('T')[0],
      'finder': finder,
      'image_url': imageUrl,
      'flag': 'foundItem',
    };
  }
}
