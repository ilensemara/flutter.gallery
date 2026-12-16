import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Keuangan + Modal Tambah Keuangan sesuai desain Figma MENU MITRA
class KeuanganPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const KeuanganPage({super.key, this.onBackToHome});

  @override
  State<KeuanganPage> createState() => _KeuanganPageState();
}

class _KeuanganPageState extends State<KeuanganPage> {
  // 0: Semua, 1: 2 Hari, 2: 1 Minggu, 3: 1 Bulan
  int _selectedPeriod = 0;

  static const List<String> _periods = [
    'Semua',
    '2 Hari',
    '1 Minggu',
    '1 Bulan',
  ];

  void _openTambahKeuanganModal() {
    final now = DateTime.now();
    final tanggalCtrl = TextEditingController(
      text:
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
    );
    final nominalCtrl = TextEditingController();
    final keteranganCtrl = TextEditingController();
    TransaksiType selectedType = TransaksiType.masuk;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Dialog(
              backgroundColor: AppColors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tambah Keuangan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(dialogCtx),
                          borderRadius: BorderRadius.circular(16),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.textGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tanggal (DatePicker)
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: now,
                          firstDate: DateTime(2023),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModalState(() {
                            tanggalCtrl.text =
                                '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                          });
                        }
                      },
                      child: AbsorbPointer(
                        child: EcoTextField(
                          controller: tanggalCtrl,
                          hintText: 'Tanggal',
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 19,
                            color: AppColors.textGray,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Jumlah uang masuk / keluar
                    EcoTextField(
                      controller: nominalCtrl,
                      hintText: selectedType == TransaksiType.masuk
                          ? 'Jumlah uang masuk (Rp.)'
                          : 'Jumlah uang keluar (Rp.)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Jenis Transaksi dropdown
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TransaksiType>(
                          value: selectedType,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textGray,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: TransaksiType.masuk,
                              child: Text(
                                'Uang Masuk (Pemasukan)',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: TransaksiType.keluar,
                              child: Text(
                                'Uang Keluar (Pengeluaran)',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => selectedType = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Keterangan
                    EcoTextField(
                      controller: keteranganCtrl,
                      hintText: 'Keterangan (contoh: Jual Magot)',
                    ),
                    const SizedBox(height: 20),

                    // Tombol SIMPAN
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          final nominal = int.tryParse(
                            nominalCtrl.text
                                .trim()
                                .replaceAll('.', '')
                                .replaceAll(',', ''),
                          );
                          if (nominal == null || nominal <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Masukkan nominal yang valid!'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          EcoStore.instance.tambahKeuangan(
                            tanggal: tanggalCtrl.text.trim(),
                            nominalRp: nominal,
                            tipe: selectedType,
                            keterangan: keteranganCtrl.text.trim(),
                          );
                          Navigator.pop(dialogCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Catatan keuangan ${EcoStore.formatRupiahShort(nominal, withSpace: true)} berhasil disimpan!',
                              ),
                              backgroundColor: AppColors.deepGreen,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepGreen,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text(
                          'SIMPAN',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final session = store.session;

        final filteredList = _selectedPeriod == 0
            ? store.keuanganList
            : store.keuanganList
                .where((item) => item.periodeTag == _periods[_selectedPeriod])
                .toList();

        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header putih "Keuangan" sesuai Figma
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Row(
                    children: [
                      EcoBackButton(
                        onTap: widget.onBackToHome ??
                            () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: 24),
                      const Text(
                        'Keuangan',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Bagian hijau atas
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                          child: Column(
                            children: [
                              // Welcome Card Mitra
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    EcoAvatar(
                                      localAsset:
                                          'assets/images/avatar_mitra.png',
                                      networkUrl: session?.imageUrl,
                                      size: 54,
                                      borderRadius: 27,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Welcome',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.textSecondary
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            store.mitraAktif,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Filter chips periode (Semua, 2 Hari, 1 Minggu, 1 Bulan)
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(_periods.length, (i) {
                                    final active = _selectedPeriod == i;
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: i == _periods.length - 1 ? 0 : 8,
                                      ),
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => _selectedPeriod = i),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: active
                                                ? AppColors.white
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: AppColors.white
                                                  .withValues(alpha: 0.65),
                                              width: 1.2,
                                            ),
                                          ),
                                          child: Text(
                                            _periods[i],
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: active
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: active
                                                  ? AppColors.deepGreen
                                                  : AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Glass Card Pemasukan & Pengeluaran sesuai Figma
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 20, 20, 20),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: const Color(0xFFFAFAFA)
                                        .withValues(alpha: 0.5),
                                    width: 1.6,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    _summaryMetricRow(
                                      icon: Icons.arrow_downward_rounded,
                                      iconBg: const Color(0xFFFFE4E6),
                                      iconColor: const Color(0xFFE11D48),
                                      label: 'Pemasukan',
                                      amount: EcoStore.formatRupiah(
                                        store.totalPemasukan,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Divider(
                                        color: AppColors.white
                                            .withValues(alpha: 0.28),
                                        height: 1,
                                      ),
                                    ),
                                    _summaryMetricRow(
                                      icon: Icons.arrow_upward_rounded,
                                      iconBg: const Color(0xFFE0F2FE),
                                      iconColor: const Color(0xFF0284C7),
                                      label: 'Pengeluaran',
                                      amount: EcoStore.formatRupiah(
                                        store.totalPengeluaran,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom sheet putih: Tombol Tambah Keuangan + Riwayat Transaksi Keuangan
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 380),
                          padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Container(
                                  width: 28,
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Tombol Tambah Keuangan
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _openTambahKeuanganModal,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.deepGreen,
                                    foregroundColor: AppColors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                  ),
                                  child: const Text(
                                    'Tambah Keuangan',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              Text(
                                'Transaksi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textDeep
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 10),

                              if (filteredList.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 28),
                                  child: Center(
                                    child: Text(
                                      'Belum ada catatan keuangan pada periode ini.',
                                      style: TextStyle(
                                        color: AppColors.textGray,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ...filteredList.map(
                                  (item) => Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                color: item.tipe ==
                                                        TransaksiType.masuk
                                                    ? const Color(0xFFE8FBE8)
                                                    : const Color(0xFFFFE4E6),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                item.tipe == TransaksiType.masuk
                                                    ? Icons
                                                        .arrow_downward_rounded
                                                    : Icons
                                                        .arrow_upward_rounded,
                                                color: item.tipe ==
                                                        TransaksiType.masuk
                                                    ? AppColors.deepGreen
                                                    : const Color(0xFFE11D48),
                                                size: 20,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.judul,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors.textDeep,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    item.tanggal,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      color: AppColors.textDeep
                                                          .withValues(
                                                              alpha: 0.5),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  EcoStore.formatRupiahShort(
                                                    item.nominalRp,
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: item.tipe ==
                                                            TransaksiType.masuk
                                                        ? AppColors.deepGreen
                                                        : const Color(
                                                            0xFFE11D48),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.keteranganKg,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: AppColors.textDeep
                                                        .withValues(alpha: 0.5),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(
                                        color: Colors.grey.shade300,
                                        height: 1,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryMetricRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String amount,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 19),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
