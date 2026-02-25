import 'package:flutter/foundation.dart';

class LostItem {
  final String id;
  final String userId;
  final double xCoord;
  final double yCoord;
  final String itemDescription;
  final String itemType;
  final List<dynamic> securityQuestions;
  final DateTime dateLost;
  final DateTime datePosted;
  final String? imageUrl;
  final String? possibleRange;
  final bool? hasBounty;
  final double? bounty;
  final DateTime createdAt;
  final String flag;
  final String status;

  LostItem({
    required this.id,
    required this.userId,
    required this.xCoord,
    required this.yCoord,
    required this.itemDescription,
    required this.itemType,
    required this.securityQuestions,
    required this.dateLost,
    required this.datePosted,
    this.imageUrl,
    this.possibleRange,
    this.hasBounty,
    this.bounty,
    required this.createdAt,
    required this.flag,
    required this.status,
  });

  // factory LostItem.fromJson(Map<String, dynamic> json) {
  //   print(json);

  //   return LostItem(
  //     id: json['id'],
  //     userId: json['user_id'],
  //     xCoord: (json['x_coord'] as num).toDouble(),
  //     yCoord: (json['y_coord'] as num).toDouble(),
  //     itemDescription: json['item_description'],
  //     itemType: json['item_type'],
  //     securityQuestions: json['security_questions'] ?? [],
  //     dateLost: DateTime.parse(json['date_lost']),
  //     datePosted: DateTime.parse(json['date_posted']),
  //     imageUrl: json['image_url'],
  //     possibleRange: json['possible_range']?.toString(),
  //     hasBounty: json['has_bounty'],
  //     bounty: json['bounty'] != null ? (json['bounty'] as num).toDouble() : null,
  //     createdAt: DateTime.parse(json['created_at']),
  //     flag: json['flag'],
  //   );
  // }

  factory LostItem.fromJson(Map<String, dynamic> json) {
    debugPrint(json.toString()); // Debug: log the raw JSON to identify nulls

    return LostItem(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      xCoord: (json['x_coord'] as num?)?.toDouble() ?? 0.0,
      yCoord: (json['y_coord'] as num?)?.toDouble() ?? 0.0,
      itemDescription: json['item_description'] ?? '',
      itemType: json['item_type'] ?? '',
      securityQuestions: json['security_questions'] ?? [],
      dateLost: json['date_lost'] != null
          ? DateTime.parse(json['date_lost'])
          : DateTime.now(),
      datePosted: json['date_posted'] != null
          ? DateTime.parse(json['date_posted'])
          : DateTime.now(),
      imageUrl: json['image_url']?.toString(),
      possibleRange: json['possible_range']?.toString(),
      hasBounty: json['has_bounty'] ?? false,
      bounty: json['bounty'] != null ? (json['bounty'] as num).toDouble() : 0.0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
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
      'date_lost': dateLost.toIso8601String().split('T')[0],
      'date_posted': datePosted.toIso8601String().split('T')[0],
      'image_url': imageUrl,
      'possible_range': possibleRange,
      'has_bounty': hasBounty,
      'bounty': bounty,
      'flag': 'lostItem',
      'status': status,
    };
  }
}