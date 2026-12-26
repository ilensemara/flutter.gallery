import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../services/firestore_service.dart';

/// State management autentikasi & profil pengguna Muatin dengan persistensi lokal.
class AuthProvider extends ChangeNotifier {
  static const String _storageKey = 'muatin_auth_v1';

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
  List<UserProfile> get savedAccounts => List.unmodifiable(_accounts);
  bool get isLoggedIn => _currentUser != null;
  bool get isGuest => _isGuest;
  bool get hasEnteredApp => _currentUser != null || _isGuest;

  String get greetingName => _currentUser?.firstName ?? 'Traveler';
  String get displayName => _currentUser?.name ?? 'Traveler (Tamu)';
  String get displayEmail => _currentUser?.email ?? 'Belum masuk akun';

  Future<void>? _loadFuture;

  Future<void> loadSession() {
    _loadFuture ??= _loadSessionInternal();
    return _loadFuture!;
  }

  Future<void> _loadSessionInternal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;

      final accList = (data['accounts'] as List<dynamic>? ?? const [])
          .map((e) => UserProfile.fromMap(e as Map<String, dynamic>))
          .toList();
      if (accList.isNotEmpty) {
        _accounts
          ..clear()
          ..addAll(accList);
      }

      final currentId = data['currentUserId'] as int?;
      _isGuest = data['isGuest'] as bool? ?? false;
      if (currentId != null) {
        _currentUser = _accounts.cast<UserProfile?>().firstWhere(
              (a) => a?.id == currentId,
              orElse: () => null,
            );
      }
      notifyListeners();
    } catch (_) {
      // Abaikan di lingkungan unit test tanpa plugin binding
    }
  }

  Future<void> _saveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode({
          'accounts': _accounts.map((a) => a.toMap()).toList(),
          'currentUserId': _currentUser?.id,
          'isGuest': _isGuest,
        }),
      );
    } catch (_) {}
  }

  bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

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
        _saveSession();
        if (_firebaseReady) {
          () async {
            try {
              await FirebaseAuth.instance.signInWithEmailAndPassword(
                email: normalizedEmail,
                password: password,
              );
            } catch (_) {}
          }();
        }
        notifyListeners();
        return null;
      }
    }
    return 'Email atau password salah.';
  }

  /// Masuk menggunakan akun Google yang dipilih / diinput pengguna di Google Sign-In sheet.
  String? loginWithGoogleAccount({
    required String name,
    required String email,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Masukkan alamat email Google yang valid.';
    }
    final cleanName = name.trim().isEmpty
        ? cleanEmail.split('@').first
        : name.trim();

    final existingIdx = _accounts.indexWhere(
      (a) => a.email.toLowerCase() == cleanEmail,
    );
    if (existingIdx != -1) {
      _currentUser = _accounts[existingIdx].copyWith(isGoogleAccount: true);
      _accounts[existingIdx] = _currentUser!;
    } else {
      final created = UserProfile(
        id: _accounts.length + 1,
        name: cleanName,
        email: cleanEmail,
        password: '',
        avatarIndex: 2,
        isGoogleAccount: true,
      );
      _accounts.add(created);
      _currentUser = created;
    }
    _isGuest = false;
    _saveSession();
    notifyListeners();
    return null;
  }

  /// Masuk sebagai tamu tanpa akun.
  void continueAsGuest() {
    _currentUser = null;
    _isGuest = true;
    _saveSession();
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
      avatarIndex: 2,
    );
    _accounts.add(created);
    _currentUser = created;
    _isGuest = false;
    _saveSession();
    if (_firebaseReady) {
      () async {
        try {
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: cleanEmail,
            password: password,
          );
          await FirestoreService.instance.saveUserProfile(
            name: cleanName,
            email: cleanEmail,
            avatarIndex: created.avatarIndex,
          );
        } catch (_) {}
      }();
    }
    notifyListeners();
    return null;
  }

  /// Mengirim tautan atur ulang password.
  String? sendPasswordReset(String email) {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty || !clean.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (_firebaseReady) {
      FirebaseAuth.instance.sendPasswordResetEmail(email: clean).catchError(
        (_) {},
      );
    }
    return null;
  }

  /// Memperbarui nama, avatar, atau foto kamera/galeri pengguna.
  String? updateProfile({
    required String name,
    int? avatarIndex,
    String? photoBase64,
    bool clearPhoto = false,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return 'Nama tidak boleh kosong.';
    }
    if (_currentUser == null) return 'Kamu belum masuk akun.';

    final updated = _currentUser!.copyWith(
      name: cleanName,
      avatarIndex: avatarIndex ?? _currentUser!.avatarIndex,
      photoBase64: photoBase64,
      clearPhoto: clearPhoto,
    );
    final idx = _accounts.indexWhere((a) => a.id == updated.id);
    if (idx != -1) _accounts[idx] = updated;
    _currentUser = updated;
    _saveSession();
    if (_firebaseReady) {
      FirestoreService.instance.saveUserProfile(
        name: updated.name,
        email: updated.email,
        avatarIndex: updated.avatarIndex,
        photoBase64: updated.photoBase64,
      );
    }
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
    _saveSession();
    if (_firebaseReady) {
      FirestoreService.instance.saveUserProfile(
        name: updated.name,
        email: updated.email,
        avatarIndex: updated.avatarIndex,
        photoBase64: updated.photoBase64,
      );
    }
    notifyListeners();
    return null;
  }

  /// Keluar dari akun atau mode tamu.
  void logout() {
    _currentUser = null;
    _isGuest = false;
    _saveSession();
    if (_firebaseReady) {
      FirebaseAuth.instance.signOut().catchError((_) {});
    }
    notifyListeners();
  }
}
