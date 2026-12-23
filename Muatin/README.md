# Muatin

> **"Muatin dulu, baru beli."**

Aplikasi Flutter penghitung sisa kapasitas bagasi sebelum membeli barang atau oleh-oleh, dilengkapi simulasi berat langsung, saran pengeluaran barang berdasarkan prioritas, serta prakiraan cuaca & saran bawaan berbasis Open-Meteo.

## Fitur Utama

- **Manajemen Perjalanan & Tas**: Buat perjalanan dengan pencarian kota tujuan (Open-Meteo Geocoding API) dan atur batas berat bagasi serta kabin.
- **Perhitungan Kapasitas Real-Time**: Bar progres otomatis dengan status **Aman** (hijau), **Hampir penuh** (kuning, >= 80%), dan **Kelebihan** (merah, > 100%).
- **Simulasi "Kalau Beli Ini"**: Uji penambahan berat barang tanpa menyimpannya ke database.
- **Saran Barang Dikeluarkan**: Saat bagasi kelebihan, sistem menyarankan barang dengan prioritas terendah (`3 - Kalau ada sisa`) dan terberat untuk dikeluarkan lebih dulu.
- **Cuaca & Saran Bawaan**: Integrasi Open-Meteo Forecast API dengan saran otomatis (Payung/Jas Hujan, Jaket Tebal, Topi & Tabir Surya) yang dapat langsung dimasukkan ke tas.
- **Ringkasan & Checklist**: Kartu ringkasan bergaya *boarding-pass*, checklist pengemasan, dan salin daftar barang.
- **Akun, Profil & Pengaturan**: Masuk, Daftar, Lupa Password, Ubah Profil, Ganti Password, konversi satuan `kg` / `lb`, dan Mode Gelap.
- **Offline-First**: Penyimpanan lokal menggunakan SQLite (`sqflite`) di Android dan fallback memori untuk preview Web.

## Menjalankan Proyek

```bash
flutter pub get
flutter test
flutter run
```
