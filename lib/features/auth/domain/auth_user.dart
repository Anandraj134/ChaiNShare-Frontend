class AuthUser {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String jwt;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.jwt,
    this.avatarUrl,
  });

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? jwt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      jwt: jwt ?? this.jwt,
    );
  }

  factory AuthUser.fromJson(Map<String, dynamic> json, String jwt) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      jwt: jwt,
    );
  }
}
