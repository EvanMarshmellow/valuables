class FoundItem {
  final String id;
  final String userId;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final List<dynamic> securityQuestions;
  final DateTime dateFound;
  final String imageUrl;
  final DateTime createdAt;
  final String flag;
  final String status;

  FoundItem({
    required this.id,
    required this.userId,
    required this.xCoord,
    required this.yCoord,
    required this.itemDescription,
    required this.itemType,
    required this.securityQuestions,
    required this.dateFound,
    required this.imageUrl,
    required this.createdAt,
    required this.flag,
    required this.status,
  });

  factory FoundItem.fromJson(Map<String, dynamic> json) {
    return FoundItem(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      xCoord: (json['x_coord'] as num?)?.toDouble() ?? 0.0,
      yCoord: (json['y_coord'] as num?)?.toDouble() ?? 0.0,
      itemDescription: json['item_description'] ?? '',
      itemType: json['item_type'] ?? '',
      securityQuestions: json['security_questions'] ?? [],
      dateFound: DateTime.tryParse(json['date_found'] ?? '') ?? DateTime.now(),
      imageUrl: json['image_url'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      flag: json['flag'] ?? '',
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'x_coord': xCoord,
      'y_coord': yCoord,
      'item_description': itemDescription,
      'item_type': itemType,
      'security_questions': securityQuestions,
      'date_found': dateFound.toIso8601String().split('T')[0],
      'image_url': imageUrl,
      'flag': 'foundItem',
      'status': status,
    };
  }
}
