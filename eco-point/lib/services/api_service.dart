import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Model pengguna hasil login DummyJSON API
class EcoUserSession {
  final int id;
  final String username;
  final String fullName;
  final String email;
  final String imageUrl;
  final String token;

  const EcoUserSession({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.imageUrl,
    required this.token,
  });
}

/// Model Nasabah (bisa berasal dari API ReqRes/DummyJSON maupun data lokal EcoPoin)
class NasabahModel {
  final int id;
  final String nama;
  final String email;
  final String phone;
  final String? localAvatar;
  final String? networkAvatar;
  double totalSampahKg;

  NasabahModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.phone,
    this.localAvatar,
    this.networkAvatar,
    required this.totalSampahKg,
  });
}

/// Service terpusat untuk semua API yang digunakan di flutter_application_1:
/// 1. Login API: https://dummyjson.com/auth/login + SharedPreferences untuk menyimpan token
/// 2. Users/Nasabah API: https://reqres.in/api/users (+ proxy images.weserv.nl untuk Web CORS)
/// 3. QR Code API: https://api.qrserver.com/v1/create-qr-code/
class EcoApiService {
  static const String loginUrl = 'https://dummyjson.com/auth/login';
  static const String reqresUsersUrl = 'https://reqres.in/api/users';
  static const String dummyUsersUrl = 'https://dummyjson.com/users?limit=8';

  /// 1. Login menggunakan DummyJSON Auth API & menyimpan token ke SharedPreferences
  static Future<({bool success, String message, EcoUserSession? session})>
      login({
    required String username,
    required String password,
  }) async {
    try {
      // Langkah 1: Definisikan URL API dummy untuk login
      final Uri url = Uri.parse(loginUrl);

      // Langkah 2: Kirim request POST berisi username & password dari TextEditingController (.text)
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      // Langkah 3: Cek status code == 200 sebagai syarat login berhasil
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String token =
            (data['accessToken'] ?? data['token'] ?? '').toString();
        final String firstName = (data['firstName'] ?? '').toString();
        final String lastName = (data['lastName'] ?? '').toString();
        final String fullName = '$firstName $lastName'.trim().isNotEmpty
            ? '$firstName $lastName'.trim()
            : (data['username'] ?? username).toString();
        final String email =
            (data['email'] ?? '$username@ecopoin.id').toString();
        final String image = (data['image'] ?? '').toString();
        final int id = (data['id'] is int) ? data['id'] as int : 1;

        // Langkah 4: Simpan token sementara menggunakan SharedPreferences
        // SharedPreferences digunakan untuk menyimpan data kecil (seperti token login)
        // di penyimpanan lokal perangkat agar sesi login dapat diingat sementara
        // atau dipakai kembali pada request API berikutnya.
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('username', username);
        await prefs.setString('fullName', fullName);
        await prefs.setString('email', email);
        await prefs.setString('imageUrl', image);
        await prefs.setInt('userId', id);

        return (
          success: true,
          message: 'Login Berhasil! Selamat datang di EcoPoin.',
          session: EcoUserSession(
            id: id,
            username: username,
            fullName: fullName,
            email: email,
            imageUrl: image,
            token: token,
          ),
        );
      } else {
        String errorMessage = 'Login Gagal! Username atau Password salah.';
        try {
          final Map<String, dynamic> err = jsonDecode(response.body);
          if (err['message'] != null) {
            errorMessage = 'Login Gagal: ${err['message']}';
          }
        } catch (_) {}
        return (success: false, message: errorMessage, session: null);
      }
    } catch (e) {
      debugPrint('Error login API: $e');
      return (
        success: false,
        message: 'Terjadi kesalahan koneksi: $e',
        session: null,
      );
    }
  }

  /// Membaca sesi login tersimpan dari SharedPreferences (jika sudah pernah login)
  static Future<EcoUserSession?> getSavedSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    if (token == null || token.isEmpty) return null;

    return EcoUserSession(
      id: prefs.getInt('userId') ?? 1,
      username: prefs.getString('username') ?? 'emilys',
      fullName: prefs.getString('fullName') ?? 'Magot Jaya Bu Nunuk',
      email: prefs.getString('email') ?? 'emily.johnson@x.dummyjson.com',
      imageUrl: prefs.getString('imageUrl') ?? '',
      token: token,
    );
  }

  /// Menghapus token & sesi saat pengguna melakukan logout
  static Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
    await prefs.remove('fullName');
    await prefs.remove('email');
    await prefs.remove('imageUrl');
    await prefs.remove('userId');
  }

  /// 2. Mengambil daftar nasabah dari API ReqRes (https://reqres.in/api/users)
  /// seperti pada flutter_application_1, dengan fallback ke DummyJSON Users API
  /// jika ReqRes membatasi akses tanpa API key.
  static Future<({List<NasabahModel> users, String sourceLabel})>
      fetchNasabahFromApi() async {
    try {
      final response = await http
          .get(Uri.parse(reqresUsersUrl))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> list = (jsonData['data'] as List<dynamic>? ?? []);
        if (list.isNotEmpty) {
          final users = list.asMap().entries.map((entry) {
            final idx = entry.key;
            final u = entry.value as Map<String, dynamic>;
            final String fullName =
                '${u['first_name'] ?? ''} ${u['last_name'] ?? ''}'.trim();
            return NasabahModel(
              id: (u['id'] is int) ? u['id'] as int : idx + 1,
              nama: fullName.isNotEmpty ? fullName : 'Nasabah #${idx + 1}',
              email: (u['email'] ?? '-').toString(),
              phone: '08574324${6371 + idx}',
              networkAvatar: (u['avatar'] ?? '').toString(),
              totalSampahKg: (98 - idx * 6).toDouble().clamp(15, 120),
            );
          }).toList();
          return (users: users, sourceLabel: 'ReqRes API (reqres.in)');
        }
      }
    } catch (e) {
      debugPrint('ReqRes API fallback triggered: $e');
    }

    // Fallback API ke DummyJSON Users jika ReqRes memerlukan API key
    try {
      final response = await http
          .get(Uri.parse(dummyUsersUrl))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> list = (jsonData['users'] as List<dynamic>? ?? []);
        if (list.isNotEmpty) {
          final users = list.asMap().entries.map((entry) {
            final idx = entry.key;
            final u = entry.value as Map<String, dynamic>;
            return NasabahModel(
              id: (u['id'] is int) ? u['id'] as int : idx + 1,
              nama: '${u['firstName'] ?? ''} ${u['lastName'] ?? ''}'.trim(),
              email: (u['email'] ?? '-').toString(),
              phone: (u['phone'] ?? '08574324${6371 + idx}').toString(),
              networkAvatar: (u['image'] ?? '').toString(),
              totalSampahKg: (98 - idx * 5).toDouble().clamp(20, 120),
            );
          }).toList();
          return (users: users, sourceLabel: 'DummyJSON API (dummyjson.com)');
        }
      }
    } catch (e) {
      debugPrint('DummyJSON Users fallback failed: $e');
    }

    return (users: <NasabahModel>[], sourceLabel: 'Data Lokal EcoPoin');
  }

  /// Helper proxy gambar (weserv.nl) jika gambar avatar diblokir CORS di Web
  static String corsProxyImageUrl(String rawUrl) {
    return 'https://images.weserv.nl/?url=${Uri.encodeComponent(rawUrl)}';
  }

  /// 3. URL QR Code Generator API (https://api.qrserver.com/v1/create-qr-code/)
  static String buildQrCodeUrl(String data, {int size = 200}) {
    return 'https://api.qrserver.com/v1/create-qr-code/?size=${size}x$size&data=${Uri.encodeComponent(data)}';
  }
}
