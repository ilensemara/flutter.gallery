import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

enum TransaksiType { masuk, keluar }

/// 3 POV Role sesuai desain Figma EcoPoin
enum UserRole { mitra, nasabah, pembeli }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.mitra:
        return 'Mitra';
      case UserRole.nasabah:
        return 'Nasabah';
      case UserRole.pembeli:
        return 'Pembeli';
    }
  }
}

class TransaksiItem {
  final String id;
  final String namaNasabah;
  final String waktu;
  final double beratKg;
  final int nominalRp;
  final String keterangan;
  final TransaksiType tipe;

  const TransaksiItem({
    required this.id,
    required this.namaNasabah,
    required this.waktu,
    required this.beratKg,
    required this.nominalRp,
    required this.keterangan,
    required this.tipe,
  });
}

class KeuanganItem {
  final String id;
  final String judul;
  final String tanggal;
  final int nominalRp;
  final String keteranganKg;
  final TransaksiType tipe;
  final String periodeTag; // '2 Hari', '1 Minggu', '1 Bulan'

  const KeuanganItem({
    required this.id,
    required this.judul,
    required this.tanggal,
    required this.nominalRp,
    required this.keteranganKg,
    required this.tipe,
    this.periodeTag = '2 Hari',
  });
}

class HargaItem {
  final String id;
  String nama;
  int hargaPerKg;

  HargaItem({
    required this.id,
    required this.nama,
    required this.hargaPerKg,
  });
}

class ProdukItem {
  final String id;
  final String nama;
  final int hargaRp;
  final double rating;
  final int terjual;
  final String satuan;
  final String assetImage;
  final String deskripsi;
  bool isFavorite;

  ProdukItem({
    required this.id,
    required this.nama,
    required this.hargaRp,
    required this.rating,
    required this.terjual,
    required this.satuan,
    required this.assetImage,
    required this.deskripsi,
    this.isFavorite = false,
  });
}

/// Store state global EcoPoin untuk 3 POV (Mitra, Nasabah, Pembeli)
/// agar Dashboard, Keuangan, Nasabah, Transaksi, Setor Sampah, Pengaturan Harga,
/// Belanja Produk, dan Profile selalu sinkron.
class EcoStore extends ChangeNotifier {
  EcoStore._();
  static final EcoStore instance = EcoStore._();

  EcoUserSession? _session;
  EcoUserSession? get session => _session;

  /// Role POV aktif: Mitra, Nasabah, atau Pembeli
  UserRole activeRole = UserRole.mitra;

  bool hideBalance = false;
  bool darkTheme = false;
  bool turnOffCard = false;
  bool onlinePayment = true;
  bool atmWithdrawals = true;
  bool paymentAbroad = false;

  // State Mitra
  int totalPemasukan = 12075000;
  int totalPengeluaran = 4805000;
  double totalSampahBulanIni = 940;
  double bobotAcuanKg = 1.0;
  int hargaPerAcuanRp = 1000;

  String mitraAktif = 'Magot Jaya Bu Nunuk';
  String apiNasabahSource = 'Data Lokal EcoPoin';

  final List<String> daftarMitra = const [
    'Magot Jaya Bu Nunuk',
    'Mitra Magot Sejahtera',
    'Bank Sampah Melati',
    'Eco Hijau Bersama',
  ];

  // State Nasabah (sesuai Figma MENU NASABAH: Mariana - Rp.360.000 - 360 Kg)
  int saldoNasabah = 360000;
  double sampahNasabahKg = 360;

  // Daftar tarif pada Pengaturan Harga sesuai Figma (3 kartu mint)
  final List<HargaItem> daftarHarga = [
    HargaItem(id: 'h-1', nama: 'Harga Mutlak', hargaPerKg: 0),
    HargaItem(id: 'h-2', nama: 'Harga Umum', hargaPerKg: 500),
    HargaItem(id: 'h-3', nama: 'Harga Petani', hargaPerKg: 1000),
  ];

  // Daftar catatan Keuangan sesuai Figma
  final List<KeuanganItem> keuanganList = [
    const KeuanganItem(
      id: 'KEU-001',
      judul: 'Jual Magot',
      tanggal: '15.30 - 17 Januari 2025',
      nominalRp: 250000,
      keteranganKg: '25 Kg',
      tipe: TransaksiType.masuk,
      periodeTag: '2 Hari',
    ),
    const KeuanganItem(
      id: 'KEU-002',
      judul: 'Perlengkapan',
      tanggal: '12.02 - 17 Januari 2025',
      nominalRp: 150000,
      keteranganKg: 'Biaya Operasional',
      tipe: TransaksiType.keluar,
      periodeTag: '2 Hari',
    ),
    const KeuanganItem(
      id: 'KEU-003',
      judul: 'Pupuk Organik',
      tanggal: '09.20 - 16 Januari 2025',
      nominalRp: 100000,
      keteranganKg: '20 Kg',
      tipe: TransaksiType.masuk,
      periodeTag: '1 Minggu',
    ),
    const KeuanganItem(
      id: 'KEU-004',
      judul: 'Penjualan Pelet',
      tanggal: '14.15 - 12 Januari 2025',
      nominalRp: 350000,
      keteranganKg: '35 Kg',
      tipe: TransaksiType.masuk,
      periodeTag: '1 Minggu',
    ),
    const KeuanganItem(
      id: 'KEU-005',
      judul: 'Tarik Saldo Nasabah',
      tanggal: '10.00 - 05 Januari 2025',
      nominalRp: 200000,
      keteranganKg: 'Pencairan',
      tipe: TransaksiType.keluar,
      periodeTag: '1 Bulan',
    ),
  ];

  // Daftar produk pada MENU PEMBELI sesuai Figma (4 produk: Magot, Pupuk Organik, Pelet, Kompos)
  final List<ProdukItem> daftarProduk = [
    ProdukItem(
      id: 'prod-magot',
      nama: 'Magot',
      hargaRp: 6000,
      rating: 4.9,
      terjual: 120,
      satuan: '500 gr',
      assetImage: 'assets/images/produk_magot.png',
      deskripsi:
          'Larva BSF (Magot) berkualitas tinggi hasil budidaya mitra EcoPoin, kaya protein untuk pakan ikan dan unggas.',
      isFavorite: true,
    ),
    ProdukItem(
      id: 'prod-pupuk',
      nama: 'Pupuk Organik',
      hargaRp: 5000,
      rating: 4.8,
      terjual: 98,
      satuan: '1 Kg',
      assetImage: 'assets/images/produk_pupuk.png',
      deskripsi:
          'Pupuk organik kasgot murni yang kaya unsur hara untuk menyuburkan tanaman hias, sayur, dan buah.',
      isFavorite: true,
    ),
    ProdukItem(
      id: 'prod-pelet',
      nama: 'Pelet',
      hargaRp: 10000,
      rating: 4.9,
      terjual: 84,
      satuan: '1 Kg',
      assetImage: 'assets/images/produk_pelet.png',
      deskripsi:
          'Pelet pakan ternak dan ikan berbahan campuran magot olahan, bernutrisi tinggi dan ramah lingkungan.',
      isFavorite: true,
    ),
    ProdukItem(
      id: 'prod-kompos',
      nama: 'Kompos',
      hargaRp: 8000,
      rating: 4.8,
      terjual: 76,
      satuan: '1 Kg',
      assetImage: 'assets/images/produk_kompos.png',
      deskripsi:
          'Kompos organik matang dari pengolahan sampah rumah tangga pilihan untuk memperbaiki struktur tanah.',
      isFavorite: true,
    ),
  ];

  // Keranjang belanja Pembeli (produkId -> qty)
  final Map<String, int> keranjang = {};

  final List<NasabahModel> nasabahLokal = [
    NasabahModel(
      id: 1,
      nama: 'Maman',
      email: 'maman@ecopoin.id',
      phone: '085743246370',
      localAvatar: 'assets/images/avatar_maman.png',
      totalSampahKg: 98,
    ),
    NasabahModel(
      id: 2,
      nama: 'Mariana',
      email: 'marianasword@gmail.com',
      phone: '085743246371',
      localAvatar: 'assets/images/avatar_mariana.png',
      totalSampahKg: 360,
    ),
    NasabahModel(
      id: 3,
      nama: 'Jimanti',
      email: 'jimanti@ecopoin.id',
      phone: '085743246372',
      localAvatar: 'assets/images/avatar_jimanti.png',
      totalSampahKg: 78,
    ),
    NasabahModel(
      id: 4,
      nama: 'Hartono',
      email: 'hartono@ecopoin.id',
      phone: '085743246373',
      localAvatar: 'assets/images/avatar_hartono.png',
      totalSampahKg: 74,
    ),
    NasabahModel(
      id: 5,
      nama: 'Munir',
      email: 'munir@ecopoin.id',
      phone: '085743246374',
      localAvatar: 'assets/images/avatar_munir.png',
      totalSampahKg: 69,
    ),
    NasabahModel(
      id: 6,
      nama: 'Sabar',
      email: 'sabar@ecopoin.id',
      phone: '085743246375',
      localAvatar: 'assets/images/avatar_sabar.png',
      totalSampahKg: 67,
    ),
    NasabahModel(
      id: 7,
      nama: 'Dani',
      email: 'dani@ecopoin.id',
      phone: '085743246376',
      localAvatar: 'assets/images/avatar_dani.png',
      totalSampahKg: 64,
    ),
    NasabahModel(
      id: 8,
      nama: 'Mas Bre',
      email: 'masbre@ecopoin.id',
      phone: '085743246377',
      localAvatar: 'assets/images/avatar_masbre.png',
      totalSampahKg: 60,
    ),
  ];

  List<NasabahModel> nasabahApi = [];

  final List<TransaksiItem> transaksiList = [
    const TransaksiItem(
      id: 'TRX-001',
      namaNasabah: 'Maman',
      waktu: '15.30 - 17 Januari 2025',
      beratKg: 0.7,
      nominalRp: 3500,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-002',
      namaNasabah: 'Maman',
      waktu: '12.02 - 17 Januari 2025',
      beratKg: 0.3,
      nominalRp: 1500,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-003',
      namaNasabah: 'Mariana',
      waktu: '09.20 - 17 Januari 2025',
      beratKg: 2.7,
      nominalRp: 13500,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-004',
      namaNasabah: 'Jimanti',
      waktu: '14.34 - 16 Januari 2025',
      beratKg: 1.0,
      nominalRp: 5000,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-005',
      namaNasabah: 'Munir',
      waktu: '11.10 - 16 Januari 2025',
      beratKg: 0.2,
      nominalRp: 1000,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-006',
      namaNasabah: 'Hartono',
      waktu: '09.32 - 16 Januari 2025',
      beratKg: 0.3,
      nominalRp: 1500,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-007',
      namaNasabah: 'Mariana',
      waktu: '09.30 - 16 Januari 2025',
      beratKg: 0.4,
      nominalRp: 2000,
      keterangan: 'Tukar Sabun Refill',
      tipe: TransaksiType.keluar,
    ),
    const TransaksiItem(
      id: 'TRX-008',
      namaNasabah: 'Munir',
      waktu: '15.30 - 15 Januari 2025',
      beratKg: 2.0,
      nominalRp: 10000,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-009',
      namaNasabah: 'Mariana',
      waktu: '12.30 - 15 Januari 2025',
      beratKg: 0.9,
      nominalRp: 4500,
      keterangan: 'Setor Sampah Organik',
      tipe: TransaksiType.masuk,
    ),
    const TransaksiItem(
      id: 'TRX-010',
      namaNasabah: 'Jimanti',
      waktu: '10.20 - 15 Januari 2025',
      beratKg: 1.1,
      nominalRp: 5500,
      keterangan: 'Tarik Saldo Tunai',
      tipe: TransaksiType.keluar,
    ),
  ];

  void setSession(EcoUserSession? session) {
    _session = session;
    notifyListeners();
  }

  void setRole(UserRole role) {
    if (activeRole == role) return;
    activeRole = role;
    notifyListeners();
  }

  void setMitraAktif(String mitra) {
    mitraAktif = mitra;
    notifyListeners();
  }

  void updateDisplayName(String newName) {
    if (_session != null) {
      _session = EcoUserSession(
        id: _session!.id,
        username: _session!.username,
        fullName: newName,
        email: _session!.email,
        imageUrl: _session!.imageUrl,
        token: _session!.token,
      );
    } else {
      mitraAktif = newName;
    }
    notifyListeners();
  }

  void toggleHideBalance() {
    hideBalance = !hideBalance;
    notifyListeners();
  }

  void setApiNasabah(List<NasabahModel> users, String sourceLabel) {
    nasabahApi = users;
    apiNasabahSource = sourceLabel;
    notifyListeners();
  }

  String _formatNow() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '$hh.$mm - ${now.day} ${bulan[now.month - 1]} ${now.year}';
  }

  void setorSampah({
    required NasabahModel nasabah,
    required double beratKg,
  }) {
    final int nominal = ((beratKg / bobotAcuanKg) * hargaPerAcuanRp).round();
    nasabah.totalSampahKg += beratKg;
    totalSampahBulanIni += beratKg;
    totalPemasukan += nominal;

    if (nasabah.nama.toLowerCase().contains('mariana')) {
      sampahNasabahKg += beratKg;
      saldoNasabah += nominal;
    }

    final waktu = _formatNow();
    transaksiList.insert(
      0,
      TransaksiItem(
        id: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
        namaNasabah: nasabah.nama,
        waktu: waktu,
        beratKg: beratKg,
        nominalRp: nominal,
        keterangan: 'Setor Sampah Organik',
        tipe: TransaksiType.masuk,
      ),
    );
    notifyListeners();
  }

  /// Tambah catatan Pemasukan / Pengeluaran pada halaman Keuangan
  void tambahKeuangan({
    required String tanggal,
    required int nominalRp,
    required TransaksiType tipe,
    required String keterangan,
    String keteranganKg = '',
  }) {
    if (tipe == TransaksiType.masuk) {
      totalPemasukan += nominalRp;
    } else {
      totalPengeluaran += nominalRp;
    }

    keuanganList.insert(
      0,
      KeuanganItem(
        id: 'KEU-${DateTime.now().millisecondsSinceEpoch}',
        judul: keterangan.isNotEmpty
            ? keterangan
            : (tipe == TransaksiType.masuk ? 'Pemasukan' : 'Pengeluaran'),
        tanggal: tanggal.isNotEmpty ? tanggal : _formatNow(),
        nominalRp: nominalRp,
        keteranganKg: keteranganKg.isNotEmpty
            ? keteranganKg
            : (tipe == TransaksiType.masuk ? 'Uang Masuk' : 'Uang Keluar'),
        tipe: tipe,
        periodeTag: '2 Hari',
      ),
    );
    notifyListeners();
  }

  /// Tarik saldo dari POV Nasabah
  bool tarikSaldoNasabah({required int nominalRp, required String metode}) {
    if (nominalRp <= 0 || nominalRp > saldoNasabah) return false;
    saldoNasabah -= nominalRp;
    transaksiList.insert(
      0,
      TransaksiItem(
        id: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
        namaNasabah: 'Mariana',
        waktu: _formatNow(),
        beratKg: 0,
        nominalRp: nominalRp,
        keterangan: 'Tarik Saldo ($metode)',
        tipe: TransaksiType.keluar,
      ),
    );
    notifyListeners();
    return true;
  }

  /// CRUD Pengaturan Harga sesuai Figma
  void tambahHarga({required String nama, required int hargaPerKg}) {
    daftarHarga.add(
      HargaItem(
        id: 'h-${DateTime.now().millisecondsSinceEpoch}',
        nama: nama,
        hargaPerKg: hargaPerKg,
      ),
    );
    if (hargaPerKg > 0) {
      hargaPerAcuanRp = hargaPerKg;
    }
    notifyListeners();
  }

  void updateHarga({
    required String id,
    required String nama,
    required int hargaPerKg,
  }) {
    final idx = daftarHarga.indexWhere((h) => h.id == id);
    if (idx != -1) {
      daftarHarga[idx].nama = nama;
      daftarHarga[idx].hargaPerKg = hargaPerKg;
      if (hargaPerKg > 0) {
        hargaPerAcuanRp = hargaPerKg;
      }
      notifyListeners();
    }
  }

  void hapusHarga(String id) {
    daftarHarga.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void ubahHarga({required double bobotKg, required int hargaRp}) {
    bobotAcuanKg = bobotKg;
    hargaPerAcuanRp = hargaRp;
    notifyListeners();
  }

  // Keranjang & Favorit POV Pembeli
  void toggleFavorite(String produkId) {
    final idx = daftarProduk.indexWhere((p) => p.id == produkId);
    if (idx != -1) {
      daftarProduk[idx].isFavorite = !daftarProduk[idx].isFavorite;
      notifyListeners();
    }
  }

  void tambahKeranjang(String produkId) {
    keranjang[produkId] = (keranjang[produkId] ?? 0) + 1;
    notifyListeners();
  }

  void kurangiKeranjang(String produkId) {
    final current = keranjang[produkId] ?? 0;
    if (current <= 1) {
      keranjang.remove(produkId);
    } else {
      keranjang[produkId] = current - 1;
    }
    notifyListeners();
  }

  int get totalItemKeranjang =>
      keranjang.values.fold(0, (sum, qty) => sum + qty);

  int get totalHargaKeranjang {
    int total = 0;
    for (final entry in keranjang.entries) {
      final prod = daftarProduk.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => daftarProduk.first,
      );
      total += prod.hargaRp * entry.value;
    }
    return total;
  }

  int checkoutKeranjang({required String namaPembeli}) {
    if (keranjang.isEmpty) return 0;
    final total = totalHargaKeranjang;
    final itemsSummary = keranjang.entries.map((e) {
      final p = daftarProduk.firstWhere((item) => item.id == e.key);
      return '${p.nama} x${e.value}';
    }).join(', ');

    final waktu = _formatNow();
    transaksiList.insert(
      0,
      TransaksiItem(
        id: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
        namaNasabah: namaPembeli,
        waktu: waktu,
        beratKg: totalItemKeranjang.toDouble(),
        nominalRp: total,
        keterangan: 'Beli $itemsSummary',
        tipe: TransaksiType.keluar,
      ),
    );
    keuanganList.insert(
      0,
      KeuanganItem(
        id: 'KEU-${DateTime.now().millisecondsSinceEpoch}',
        judul: 'Penjualan ($itemsSummary)',
        tanggal: waktu,
        nominalRp: total,
        keteranganKg: '$totalItemKeranjang item',
        tipe: TransaksiType.masuk,
        periodeTag: '2 Hari',
      ),
    );
    totalPemasukan += total;
    keranjang.clear();
    notifyListeners();
    return total;
  }

  static String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIdx = str.length - i;
      buffer.write(str[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp.$buffer,00';
  }

  static String formatRupiahShort(int amount, {bool withSpace = false}) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIdx = str.length - i;
      buffer.write(str[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return withSpace ? 'Rp. $buffer' : 'Rp.$buffer';
  }

  static String formatKg(double kg) {
    if (kg == kg.roundToDouble()) {
      return '${kg.toInt()} Kg';
    }
    return '${kg.toStringAsFixed(1).replaceAll('.', ',')} Kg';
  }
}
