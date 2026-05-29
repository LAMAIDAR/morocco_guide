class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> favoriteIds;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.favoriteIds = const [],
  });

  factory AppUser.fromMap(String id, Map<String, dynamic>? data) {
    final map = data ?? <String, dynamic>{};
    return AppUser(
      id: id,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'visitor').toString(),
      favoriteIds: List<String>.from(map['favorites'] ?? const <String>[]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'favorites': favoriteIds,
    };
  }
}