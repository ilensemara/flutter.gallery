import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'keuangan_page.dart';
import 'settings_page.dart';

/// Halaman Beranda POV Nasabah sesuai desain Figma MENU NASABAH
class HomeNasabahPage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeNasabahPage({super.key, required this.onNavigateTab});

  void _showPilihMitraSheet(BuildContext context, EcoStore store) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Lokasi Mitra Bank Sampah',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDeep,
                ),
              ),
              const SizedBox(height: 12),
              ...store.daftarMitra.map((mitra) {
                final selected = store.mitraAktif == mitra;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: Icon(
                    Icons.location_on_rounded,
                    color: selected ? AppColors.deepGreen : AppColors.textGray,
                  ),
                  title: Text(
                    mitra,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          selected ? AppColors.deepGreen : AppColors.textDeep,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.deepGreen,
                        )
                      : null,
                  onTap: () {
                    store.setMitraAktif(mitra);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Mitra diubah ke $mitra'),
                        backgroundColor: AppColors.deepGreen,
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showTarikSaldoDialog(BuildContext context, EcoStore store) {
    final nominalCtrl = TextEditingController();
    String metode = 'Tunai di Mitra';

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Tarik Saldo Nasabah',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo tersedia: ${EcoStore.formatRupiahShort(store.saldoNasabah)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  EcoTextField(
                    controller: nominalCtrl,
                    hintText: 'Nominal penarikan (Rp.)',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: metode,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Tunai di Mitra',
                        child: Text('Tunai di Mitra'),
                      ),
                      DropdownMenuItem(
                        value: 'Transfer Bank',
                        child: Text('Transfer Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'E-Wallet (DANA / GoPay)',
                        child: Text('E-Wallet (DANA / GoPay)'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => metode = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepGreen,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () {
                    final nominal = int.tryParse(
                      nominalCtrl.text.trim().replaceAll('.', ''),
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
                    final ok = store.tarikSaldoNasabah(
                      nominalRp: nominal,
                      metode: metode,
                    );
                    Navigator.pop(dialogCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Penarikan ${EcoStore.formatRupiahShort(nominal)} via $metode berhasil!'
                              : 'Saldo tidak mencukupi!',
                        ),
                        backgroundColor:
                            ok ? AppColors.deepGreen : Colors.red,
                      ),
                    );
                  },
                  child: const Text('Tarik Saldo'),
                ),
              ],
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
        final displayName =
            session != null && session.fullName.isNotEmpty
                ? session.fullName.toUpperCase()
                : 'MARIANA';

        final riwayatMariana = store.transaksiList
            .where((t) => t.namaNasabah.toLowerCase().contains('mariana'))
            .toList();
        final latestTransaksi = (riwayatMariana.isNotEmpty
                ? riwayatMariana
                : store.transaksiList)
            .take(4)
            .toList();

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

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Area hijau atas: Welcome Card + Glass Saldo + Bar Mitra
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                          child: Column(
                            children: [
                              // Welcome Card Nasabah (Mariana) + switcher POV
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
                                          'assets/images/avatar_mariana.png',
                                      networkUrl: session?.imageUrl,
                                      size: 58,
                                      borderRadius: 29,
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
                                              fontSize: 13,
                                              color: AppColors.textSecondary
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            displayName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const EcoRoleBadgeButton(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Kartu Glass Saldo & Total Sampah (3 Quick Actions sesuai Figma)
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(18, 18, 18, 20),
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
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          'Total Saldo',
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
                                          ? 'Rp ••••••••'
                                          : EcoStore.formatRupiahShort(
                                              store.saldoNasabah,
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
                                      EcoStore.formatKg(store.sampahNasabahKg),
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 18),

                                    // 3 Quick Action buttons sesuai Figma MENU NASABAH
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _NasabahActionTile(
                                          icon: Icons
                                              .arrow_circle_right_rounded,
                                          label: 'Transaksi',
                                          onTap: () => onNavigateTab(1),
                                        ),
                                        _NasabahActionTile(
                                          icon: Icons
                                              .account_balance_wallet_rounded,
                                          label: 'Tarik Saldo',
                                          onTap: () => _showTarikSaldoDialog(
                                            context,
                                            store,
                                          ),
                                        ),
                                        _NasabahActionTile(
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
                              const SizedBox(height: 14),

                              // Kartu Lokasi Mitra + Tombol UBAH sesuai Figma MENU NASABAH
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softMintCard,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      color: AppColors.deepGreen,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Mitra Anda',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: AppColors.deepGreen
                                                  .withValues(alpha: 0.7),
                                            ),
                                          ),
                                          Text(
                                            store.mitraAktif,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.deepGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      height: 32,
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            _showPilihMitraSheet(context, store),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.deepGreen,
                                          foregroundColor: AppColors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: const Text(
                                          'UBAH',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom sheet putih Transaksi Nasabah
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 340),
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
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const KeuanganPage(),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Keuangan',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.deepGreen,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      GestureDetector(
                                        onTap: () => onNavigateTab(1),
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
                                            trx.beratKg > 0
                                                ? EcoStore.formatKg(trx.beratKg)
                                                : EcoStore.formatRupiahShort(
                                                    trx.nominalRp,
                                                  ),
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

class _NasabahActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NasabahActionTile({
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
