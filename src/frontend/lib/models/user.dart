class User {
  final int id;
  final String username;
  final String? phone;
  final String? realName;
  final String role;
  final String? avatar;
  final String? grade;
  final int status;
  final int coins;

  User({
    required this.id,
    required this.username,
    required this.role,
    required this.status,
    this.phone,
    this.realName,
    this.avatar,
    this.grade,
    this.coins = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String,
      phone: json['phone'] as String?,
      realName: json['realName'] as String?,
      role: json['role'] as String? ?? 'student',
      avatar: json['avatar'] as String?,
      grade: json['grade'] as String?,
      status: (json['status'] as num?)?.toInt() ?? 1,
      coins: (json['coins'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'phone': phone,
        'realName': realName,
        'role': role,
        'avatar': avatar,
        'grade': grade,
        'status': status,
        'coins': coins,
      };

  String get displayName =>
      (realName != null && realName!.isNotEmpty) ? realName! : username;
}

class LoginResult {
  final String token;
  final User user;

  LoginResult({required this.token, required this.user});

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
        token: json['token'] as String,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );
}
