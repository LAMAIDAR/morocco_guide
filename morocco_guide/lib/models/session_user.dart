class SessionUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String photoUrl;
  final bool emailVerified;
  final String? createdAt;

  const SessionUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.photoUrl,
    required this.emailVerified,
    this.createdAt,
  });

  String get uid => id;
  String get displayName => name;
  String get photoURL => photoUrl;

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }

  factory SessionUser.fromMap(Map<String, dynamic> data) {
    return SessionUser(
      id: (data['id'] ?? '').toString(),
      name: (data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      role: (data['role'] ?? 'visitor').toString(),
      photoUrl: (data['photoUrl'] ?? '').toString(),
      emailVerified: _toBool(data['emailVerified'] ?? data['email_verified']),
      createdAt: (data['createdAt'] ?? data['created_at'])?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'photoUrl': photoUrl,
      'emailVerified': emailVerified,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }

  SessionUser copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? photoUrl,
    bool? emailVerified,
    String? createdAt,
  }) {
    return SessionUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
