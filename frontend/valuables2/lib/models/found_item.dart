class FoundItem {
  final String id;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final Map<String, dynamic>? securityQuestion;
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
    this.securityQuestion,
    required this.dateFound,
    required this.finder,
    required this.imageUrl,
    required this.createdAt,
    required this.flag,
  });

  factory FoundItem.fromJson(Map<String, dynamic> json) {
    return FoundItem(
      id: json['id'],
      xCoord: json['x_coord'],
      yCoord: json['y_coord'],
      itemDescription: json['item_description'],
      itemType: json['item_type'],
      securityQuestion: json['security_question'],
      dateFound: DateTime.parse(json['date_found']),
      finder: json['finder'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      flag: json['flag'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x_coord': xCoord,
      'y_coord': yCoord,
      'item_description': itemDescription,
      'item_type': itemType,
      'security_question': securityQuestion,
      'date_found': dateFound.toIso8601String(),
      'finder': finder,
      'image_url': imageUrl,
      'flag': flag,
    };
  }
}
