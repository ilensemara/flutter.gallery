import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'keuangan_page.dart';
import 'setor_sampah_page.dart';
import 'settings_page.dart';

/// Halaman Beranda / Dashboard Mitra EcoPoin sesuai desain Figma node 1:519
class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomePage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final session = store.session;
        final displayName = session != null && session.fullName.isNotEmpty
            ? '${store.mitraAktif} (${session.username})'
            : store.mitraAktif;

        final topNasabah = store.nasabahLokal.take(4).toList();
        final latestTransaksi = store.transaksiList.take(3).toList();

        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header putih dengan Logo Horizontal EcoPoin
                Container(
                  width: double.infinity,
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Image.asset(
                      'assets/images/logo_horizontal.png',
                      height: 46,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // Konten scrollable
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Bagian hijau atas: Welcome Card + Balance Card
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                          child: Column(
                            children: [
                              // Kartu Welcome putih membulat (radius 30, shadow)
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
                                          Colors.black.withValues(alpha: 0.20),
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
                                      size: 60,
                                      borderRadius: 30,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Welcome',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: AppColors.textSecondary
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            displayName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 18.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const EcoRoleBadgeButton(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Kartu Glass Total Pemasukan & Total Sampah Bulan Ini
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(18, 20, 18, 22),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: const Color(0xFFFAFAFA)
                                        .withValues(alpha: 0.5),
                                    width: 1.8,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Baris label + tombol sembunyikan saldo (mata)
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          'Total Pemasukan',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.white
                                                .withValues(alpha: 0.72),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: InkWell(
                                            onTap: store.toggleHideBalance,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                store.hideBalance
                                                    ? Icons
                                                        .visibility_off_outlined
                                                    : Icons.visibility_outlined,
                                                color: AppColors.white,
                                                size: 21,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      store.hideBalance
                                          ? 'Rp ••••••••••'
                                          : EcoStore.formatRupiah(
                                              store.totalPemasukan,
                                            ),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 8,
                                      ),
                                      child: Divider(
                                        color: AppColors.white
                                            .withValues(alpha: 0.3),
                                        height: 1,
                                      ),
                                    ),
                                    Text(
                                      'Total Sampah Bulan Ini',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.white
                                            .withValues(alpha: 0.72),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      EcoStore.formatKg(
                                        store.totalSampahBulanIni,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 18),

                                    // 4 Tombol Quick Action (#E9FFAB) sesuai Figma
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        _QuickActionTile(
                                          icon: Icons
                                              .arrow_circle_right_rounded,
                                          label: 'Transaksi',
                                          onTap: () => onNavigateTab(1),
                                        ),
                                        _QuickActionTile(
                                          icon: Icons.people_alt_rounded,
                                          label: 'Nasabah',
                                          onTap: () => onNavigateTab(2),
                                        ),
                                        _QuickActionTile(
                                          icon: Icons
                                              .account_balance_wallet_rounded,
                                          label: 'Keuangan',
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const KeuanganPage(),
                                              ),
                                            );
                                          },
                                        ),
                                        _QuickActionTile(
                                          icon: Icons.grid_view_rounded,
                                          label: 'Pengaturan',
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const SettingsPage(
                                                  showWhiteHeader: true,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom Sheet Putih (#F6F6F6, radius atas 30)
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 360),
                          padding: const EdgeInsets.fromLTRB(22, 12, 22, 110),
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Handle bar kecil di tengah atas
                              Center(
                                child: Container(
                                  width: 24,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Bagian Nasabah Paling aktif
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Nasabah Paling aktif',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textDeep
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => onNavigateTab(2),
                                    child: const Text(
                                      'Lihat semua',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: topNasabah.map((nasabah) {
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SetorSampahPage(
                                            nasabah: nasabah,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Column(
                                      children: [
                                        EcoAvatar(
                                          localAsset: nasabah.localAvatar,
                                          networkUrl: nasabah.networkAvatar,
                                          size: 56,
                                          borderRadius: 18,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          nasabah.nama,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textDeep,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 24),

                              // Bagian Transaksi terbaru
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Transaksi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textDeep
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => onNavigateTab(1),
                                    child: const Text(
                                      'Riwayat',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...latestTransaksi.map(
                                (trx) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.receipt_long_rounded,
                                          color: AppColors.deepGreen,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              trx.namaNasabah,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textDeep,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            EcoStore.formatKg(trx.beratKg),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textDeep,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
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
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.limeYellow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppColors.deepGreen, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
