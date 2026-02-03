class LostItem {
  final String id;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final Map<String, dynamic>? securityQuestion;
  final DateTime dateLost;
  final DateTime datePosted;
  final String itemOwner;
  final String imageUrl;
  final String possibleRange;
  final bool hasBonus;
  final double bounty;
  final DateTime createdAt;
  final String flag;

  LostItem({
    required this.id,
    required this.xCoord,
    required this.yCoord,
    required this.itemDescription,
    required this.itemType,
    this.securityQuestion,
    required this.dateLost,
    required this.datePosted,
    required this.itemOwner,
    required this.imageUrl,
    required this.possibleRange,
    required this.hasBonus,
    required this.bounty,
    required this.createdAt,
    required this.flag,
  });

  factory LostItem.fromJson(Map<String, dynamic> json) {
    return LostItem(
      id: json['id'],
      xCoord: json['x_coord'],
      yCoord: json['y_coord'],
      itemDescription: json['item_description'],
      itemType: json['item_type'],
      securityQuestion: json['security_question'],
      dateLost: DateTime.parse(json['date_lost']),
      datePosted: DateTime.parse(json['date_posted']),
      itemOwner: json['item_owner'],
      imageUrl: json['image_url'],
      possibleRange: json['possible_range'],
      hasBonus: json['has_bonus'],
      bounty: (json['bounty'] as num).toDouble(),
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
      'date_lost': dateLost.toIso8601String(),
      'date_posted': datePosted.toIso8601String(),
      'item_owner': itemOwner,
      'image_url': imageUrl,
      'possible_range': possibleRange,
      'has_bonus': hasBonus,
      'bounty': bounty,
      'flag': flag,
    };
  }
}
