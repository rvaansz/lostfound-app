class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nim,
    this.phone,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final String? nim;
  final String? phone;

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    role: (json['role'] as String?) ?? 'user',
    nim: json['nim'] as String?,
    phone: json['phone'] as String?,
  );
}
