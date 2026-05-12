class User {
  final String? id;
  final String name;
  final String email;
  final String username;
  final String? password;
  final String admin;
  final String status;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.username,
    this.password,
    this.admin = 'N',
    this.status = 'A',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? json['email'] ?? '',
      admin: _parseAdmin(json['admin']),
      status: json['status']?.toString() ?? 'A',
    );
  }

  static String _parseAdmin(dynamic value) {
    if (value is bool) return value ? 'S' : 'N';
    if (value is String) {
      if (value == 'true') return 'S';
      if (value == 'false') return 'N';
      return value;
    }
    return 'N';
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'username': username,
      if (password != null && password!.isNotEmpty) 'password': password,
      'admin': admin,
      'status': status,
    };
  }
}
