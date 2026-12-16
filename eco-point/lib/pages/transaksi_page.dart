import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Transaksi sesuai desain Figma node 1:968
class TransaksiPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const TransaksiPage({super.key, this.onBackToHome});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  // 0: Semua, 1: Uang Masuk, 2: Uang Keluar
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final all = EcoStore.instance.transaksiList;
        final filtered = all.where((item) {
          if (_selectedFilter == 1) return item.tipe == TransaksiType.masuk;
          if (_selectedFilter == 2) return item.tipe == TransaksiType.keluar;
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.surfaceLight,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header putih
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
                        'Transaksi',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),

                // Baris Filter Pill sesuai Figma: Semua, Uang Masuk, Uang Keluar + Filter
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _filterPill('Semua', 0),
                              const SizedBox(width: 8),
                              _filterPill('Uang Masuk', 1),
                              const SizedBox(width: 8),
                              _filterPill('Uang Keluar', 2),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _selectedFilter = (_selectedFilter + 1) % 3;
                          });
                        },
                        child: const Row(
                          children: [
                            Text(
                              'Filter',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.filter_alt_rounded,
                              size: 16,
                              color: Color(0xFF1D4ED8),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Daftar Transaksi
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => Divider(
                      color: Colors.grey.shade300,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final trx = filtered[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                trx.tipe == TransaksiType.masuk
                                    ? Icons.receipt_long_rounded
                                    : Icons.outbox_rounded,
                                color: trx.tipe == TransaksiType.masuk
                                    ? AppColors.deepGreen
                                    : Colors.orange.shade700,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trx.namaNasabah,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDeep,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    trx.waktu,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textDeep
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  trx.beratKg > 0
                                      ? EcoStore.formatKg(trx.beratKg)
                                      : EcoStore.formatRupiahShort(
                                          trx.nominalRp,
                                        ),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDeep,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  trx.keterangan,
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
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _filterPill(String text, int index) {
    final bool active = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.deepGreen : Colors.grey.shade300,
            width: 1.2,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? AppColors.deepGreen : AppColors.textGray,
          ),
        ),
      ),
    );
  }
}
