/// Model data akun pengguna lokal Muatin.
class UserProfile {
  final int? id;
  final String name;
  final String email;
  final String password;
  final int avatarIndex;
  final String? photoBase64;
  final bool isGoogleAccount;

  const UserProfile({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.avatarIndex = 0,
    this.photoBase64,
    this.isGoogleAccount = false,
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
    String? photoBase64,
    bool clearPhoto = false,
    bool? isGoogleAccount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      isGoogleAccount: isGoogleAccount ?? this.isGoogleAccount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'avatar_index': avatarIndex,
      'photo_base64': photoBase64,
      'is_google_account': isGoogleAccount,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String? ?? '',
      avatarIndex: map['avatar_index'] as int? ?? 0,
      photoBase64: map['photo_base64'] as String?,
      isGoogleAccount: map['is_google_account'] as bool? ?? false,
    );
  }
}
