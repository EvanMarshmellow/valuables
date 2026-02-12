class LostItem {
  final String id;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final List<dynamic> securityQuestions;
  final DateTime dateLost;
  final DateTime datePosted;
  final String itemOwner;
  final String? imageUrl;
  final String? possibleRange;
  final bool? hasBounty;
  final double? bounty;
  final DateTime createdAt;
  final String flag;

  LostItem({
    required this.id,
    required this.xCoord,
    required this.yCoord,
    required this.itemDescription,
    required this.itemType,
    required this.securityQuestions,
    required this.dateLost,
    required this.datePosted,
    required this.itemOwner,
    this.imageUrl,
    this.possibleRange,
    this.hasBounty,
    this.bounty,
    required this.createdAt,
    required this.flag,
  });

  factory LostItem.fromJson(Map<String, dynamic> json) {
    return LostItem(
      id: json['id'],
      xCoord: (json['x_coord'] as num).toDouble(),
      yCoord: (json['y_coord'] as num).toDouble(),
      itemDescription: json['item_description'],
      itemType: json['item_type'],
      securityQuestions: json['security_questions'] ?? [],
      dateLost: DateTime.parse(json['date_lost']),
      datePosted: DateTime.parse(json['date_posted']),
      itemOwner: json['item_owner'],
      imageUrl: json['image_url'],
      possibleRange: json['possible_range']?.toString(),
      hasBounty: json['has_bounty'],
      bounty: json['bounty'] != null ? (json['bounty'] as num).toDouble() : null,
      createdAt: DateTime.parse(json['created_at']),
      flag: json['flag'],
    );
  }
  // factory LostItem.fromJson(Map<String, dynamic> json) {
  //   return LostItem(
  //     id: json['id'],
  //     xCoord: json['x_coord'],
  //     yCoord: json['y_coord'],
  //     itemDescription: json['item_description'],
  //     itemType: json['item_type'],
  //     securityQuestion: json['security_question'],
  //     dateLost: DateTime.parse(json['date_lost']),
  //     datePosted: DateTime.parse(json['date_posted']),
  //     itemOwner: json['item_owner'],
  //     imageUrl: json['image_url'],
  //     possibleRange: json['possible_range'],
  //     hasBonus: json['has_bonus'],
  //     bounty: (json['bounty'] as num).toDouble(),
  //     createdAt: DateTime.parse(json['created_at']),
  //     flag: json['flag'],
  //   );
  // }

  Map<String, dynamic> toJson() {
    return {
      'x_coord': xCoord,
      'y_coord': yCoord,
      'item_description': itemDescription,
      'item_type': itemType,
      'security_questions': securityQuestions,
      'date_lost': dateLost.toIso8601String().split('T')[0],
      'date_posted': datePosted.toIso8601String().split('T')[0],
      'item_owner': itemOwner,
      'image_url': imageUrl,
      'possible_range': possibleRange,
      'has_bounty': hasBounty,
      'bounty': bounty,
      'flag': 'lostItem',
    };
  }
}
