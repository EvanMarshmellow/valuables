class Claim {
  final String id;
  final String itemId;
  final String itemType;
  final String claimantId;
  final String posterId;
  final String status;
  final Map<String, dynamic>? securityAnswers;
  final String? message;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  Claim({
    required this.id,
    required this.itemId,
    required this.itemType,
    required this.claimantId,
    required this.posterId,
    required this.status,
    this.securityAnswers,
    this.message,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
  });

  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      id: json['id'] as String,
      itemId: json['item_id'] as String,
      itemType: json['item_type'] as String,
      claimantId: json['claimant_id'] as String,
      posterId: json['poster_id'] as String,
      status: json['status'] as String,
      securityAnswers: json['security_answers'] as Map<String, dynamic>?,
      message: json['message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'item_type': itemType,
      'claimant_id': claimantId,
      'poster_id': posterId,
      'status': status,
      'security_answers': securityAnswers,
      'message': message,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }
}