class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // مثال: 'borrower' أو 'admin'
  final String? token;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'borrower',
    this.token,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      token: token ?? this.token,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'borrower',
      token: json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      if (token != null) 'token': token,
    };
  }
}