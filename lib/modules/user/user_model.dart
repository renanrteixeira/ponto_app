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
      admin: json['admin']?.toString() ?? 'N',
      status: json['status']?.toString() ?? 'A',
    );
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
