import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

/// State management autentikasi & profil pengguna Muatin (offline-first).
class AuthProvider extends ChangeNotifier {
  final List<UserProfile> _accounts = [
    const UserProfile(
      id: 1,
      name: 'Rina Putri',
      email: 'rina@muatin.com',
      password: 'password123',
      avatarIndex: 0,
    ),
  ];

  UserProfile? _currentUser;
  bool _isGuest = false;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isGuest => _isGuest;
  bool get hasEnteredApp => _currentUser != null || _isGuest;

  String get greetingName => _currentUser?.firstName ?? 'Traveler';
  String get displayName => _currentUser?.name ?? 'Traveler (Tamu)';
  String get displayEmail => _currentUser?.email ?? 'Belum masuk akun';

  /// Masuk dengan email & password. Mengembalikan pesan error jika gagal, atau null jika sukses.
  String? login({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (password.isEmpty) {
      return 'Masukkan password terlebih dahulu.';
    }

    for (final acc in _accounts) {
      if (acc.email.toLowerCase() == normalizedEmail &&
          acc.password == password) {
        _currentUser = acc;
        _isGuest = false;
        notifyListeners();
        return null;
      }
    }
    return 'Email atau password salah.';
  }

  /// Simulasi masuk cepat dengan Google untuk mode demo/offline.
  void loginWithGoogle() {
    _currentUser = _accounts.first;
    _isGuest = false;
    notifyListeners();
  }

  /// Masuk sebagai tamu tanpa akun.
  void continueAsGuest() {
    _currentUser = null;
    _isGuest = true;
    notifyListeners();
  }

  /// Daftar akun baru. Mengembalikan pesan error jika validasi gagal, atau null jika sukses.
  String? register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Masukkan email yang valid.';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    if (password != confirmPassword) {
      return 'Password tidak cocok.';
    }
    if (_accounts.any((a) => a.email.toLowerCase() == cleanEmail)) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }

    final created = UserProfile(
      id: _accounts.length + 1,
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
    _accounts.add(created);
    _currentUser = created;
    _isGuest = false;
    notifyListeners();
    return null;
  }

  /// Mengirim tautan atur ulang password (validasi lokal).
  String? sendPasswordReset(String email) {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty || !clean.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  /// Memperbarui nama & avatar profil pengguna yang sedang masuk.
  String? updateProfile({
    required String name,
    int? avatarIndex,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return 'Nama tidak boleh kosong.';
    }
    if (_currentUser == null) return 'Kamu belum masuk akun.';

    final updated = _currentUser!.copyWith(
      name: cleanName,
      avatarIndex: avatarIndex ?? _currentUser!.avatarIndex,
    );
    final idx = _accounts.indexWhere((a) => a.id == updated.id);
    if (idx != -1) _accounts[idx] = updated;
    _currentUser = updated;
    notifyListeners();
    return null;
  }

  /// Mengganti password pengguna yang sedang masuk.
  String? changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (_currentUser == null) return 'Kamu belum masuk akun.';
    if (oldPassword != _currentUser!.password) {
      return 'Password lama tidak sesuai.';
    }
    if (newPassword.length < 6) {
      return 'Password baru minimal 6 karakter.';
    }
    if (newPassword != confirmPassword) {
      return 'Ulangi password baru tidak cocok.';
    }

    final updated = _currentUser!.copyWith(password: newPassword);
    final idx = _accounts.indexWhere((a) => a.id == updated.id);
    if (idx != -1) _accounts[idx] = updated;
    _currentUser = updated;
    notifyListeners();
    return null;
  }

  /// Keluar dari akun atau mode tamu.
  void logout() {
    _currentUser = null;
    _isGuest = false;
    notifyListeners();
  }
}
