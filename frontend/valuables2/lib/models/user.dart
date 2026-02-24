class User {
  final String id;
  final String username;
  final String email;
  final String? profilePic;
  final double rating;
  final bool isOnline;
  final bool locationServiceOn;
  final double? xCoord;
  final double? yCoord;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.profilePic,
    required this.rating,
    required this.isOnline,
    required this.locationServiceOn,
    this.xCoord,
    this.yCoord,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      profilePic: json['profile_pic'] as String?,
      rating: (json['rating'] ?? 0.0).toDouble(),
      isOnline: json['is_online'] ?? false,
      locationServiceOn: json['location_service_on'] ?? false,
      xCoord: json['x_coord']?.toDouble(),
      yCoord: json['y_coord']?.toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'profile_pic': profilePic,
      'rating': rating,
      'is_online': isOnline,
      'location_service_on': locationServiceOn,
      'x_coord': xCoord,
      'y_coord': yCoord,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
