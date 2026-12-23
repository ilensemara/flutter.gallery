/// Model data akun pengguna lokal Muatin.
class UserProfile {
  final int? id;
  final String name;
  final String email;
  final String password;
  final int avatarIndex;

  const UserProfile({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.avatarIndex = 0,
  });

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Traveler';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  UserProfile copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    int? avatarIndex,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      avatarIndex: avatarIndex ?? this.avatarIndex,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'avatar_index': avatarIndex,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      avatarIndex: map['avatar_index'] as int? ?? 0,
    );
  }
}
