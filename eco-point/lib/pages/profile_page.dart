import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'detail_profile_page.dart';
import 'settings_page.dart';
import 'welcome_page.dart';

/// Halaman Profile sesuai desain Figma node 1:1783
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _copyToClipboard(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label ($value) disalin ke clipboard.'),
        backgroundColor: AppColors.deepGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showQrMemberDialog(BuildContext context, String nama, String username) {
    final qrUrl = EcoApiService.buildQrCodeUrl(
      'ECOPOIN-MEMBER-$username-$nama',
      size: 200,
    );
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'QR Member EcoPoin',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                qrUrl,
                width: 190,
                height: 190,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.qr_code_2,
                  size: 150,
                  color: AppColors.deepGreen,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              nama,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            Text(
              'ID: ECOPOIN-${username.toUpperCase()}',
              style: const TextStyle(color: AppColors.textGray, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await EcoApiService.logout();
    EcoStore.instance.setSession(null);
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final session = store.session;
        final defaultName = switch (store.activeRole) {
          UserRole.mitra => store.mitraAktif,
          UserRole.nasabah => 'Mariana S.',
          UserRole.pembeli => 'Hartono',
        };
        final defaultAvatar = switch (store.activeRole) {
          UserRole.mitra => 'assets/images/avatar_mitra.png',
          UserRole.nasabah => 'assets/images/avatar_mariana.png',
          UserRole.pembeli => 'assets/images/avatar_hartono.png',
        };
        final nama = session?.fullName ?? defaultName;
        final email = session?.email ?? 'marianasword@gmail.com';
        final castag = '\$${session?.username ?? 'nextarui'}';
        const accountNumber = '903402383011';

        return Scaffold(
          backgroundColor: AppColors.darkGreenBg,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header Profile + Dekorasi + Avatar + Nama + Email
                  Stack(
                    children: [
                      Positioned(
                        top: -60,
                        left: -50,
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.06),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 40,
                        right: -70,
                        child: Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
                        child: Column(
                          children: [
                            // Baris judul Profile + ikon Settings
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Profile',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Settings',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SettingsPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.settings_outlined,
                                    color: AppColors.white,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Avatar bundar dengan border transparan sesuai Figma
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      AppColors.white.withValues(alpha: 0.35),
                                  width: 2,
                                ),
                              ),
                              child: EcoAvatar(
                                localAsset: defaultAvatar,
                                networkUrl: session?.imageUrl,
                                size: 74,
                                borderRadius: 37,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              nama,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.65),
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Kartu Putih Personal Account Information sesuai Figma
                            Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.fromLTRB(20, 18, 20, 12),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Personal Account Information',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDeep,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Divider(
                                    color: AppColors.border,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 14),
                                  _infoRow(
                                    label: '\$Castag',
                                    value: castag,
                                    onCopy: () => _copyToClipboard(
                                      context,
                                      '\$Castag',
                                      castag,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _infoRow(
                                    label: 'Account Number',
                                    value: accountNumber,
                                    onCopy: () => _copyToClipboard(
                                      context,
                                      'Account Number',
                                      accountNumber,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const DetailProfilePage(),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: AppColors.textDeep,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Bottom sheet General & Help Support sesuai Figma
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 110),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Switcher 3 POV: Mitra / Nasabah / Pembeli
                        Text(
                          'Mode Tampilan (POV)',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDeep.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: UserRole.values.map((r) {
                              final active = store.activeRole == r;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => store.setRole(r),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.deepGreen
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      r.label,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: active
                                            ? AppColors.white
                                            : AppColors.textGray,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 22),

                        Text(
                          'General',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDeep.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _toggleTile(
                          icon: Icons.verified_user_outlined,
                          title: 'Online Payment',
                          subtitle: 'Unblock PIN or CVV and more',
                          value: store.onlinePayment,
                          onChanged: (v) {
                            store.onlinePayment = v;
                            store.setSession(store.session);
                          },
                        ),
                        const SizedBox(height: 14),
                        _toggleTile(
                          icon: Icons.credit_score_outlined,
                          title: 'ATM Withdrawals',
                          subtitle: 'Enable cash withdrawals',
                          value: store.atmWithdrawals,
                          onChanged: (v) {
                            store.atmWithdrawals = v;
                            store.setSession(store.session);
                          },
                        ),
                        const SizedBox(height: 14),
                        _toggleTile(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Payment Abroad',
                          subtitle: 'Enable this card abroad',
                          value: store.paymentAbroad,
                          onChanged: (v) {
                            store.paymentAbroad = v;
                            store.setSession(store.session);
                          },
                        ),
                        const SizedBox(height: 22),

                        Text(
                          'Help Support',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDeep.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Tombol QR Member (api.qrserver.com)
                        Card(
                          elevation: 0,
                          color: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.qr_code_2_rounded,
                              color: AppColors.deepGreen,
                            ),
                            title: const Text(
                              'Tampilkan QR Member',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: const Text(
                              'Dibuat menggunakan API qrserver.com',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _showQrMemberDialog(
                              context,
                              nama,
                              session?.username ?? 'emilys',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Tombol Logout (menghapus token dari SharedPreferences)
                        Card(
                          elevation: 0,
                          color: Colors.red.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.logout_rounded,
                              color: Colors.red.shade700,
                            ),
                            title: Text(
                              'Keluar Akun (Logout)',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.red.shade700,
                              ),
                            ),
                            subtitle: const Text(
                              'Hapus token sesi dari SharedPreferences',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            onTap: () => _logout(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    required VoidCallback onCopy,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            color: AppColors.textDeep.withValues(alpha: 0.45),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDeep,
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onCopy,
          child: Icon(
            Icons.copy_rounded,
            size: 16,
            color: AppColors.textDeep.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.deepGreen, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDeep,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textDeep.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppColors.white,
          activeTrackColor: AppColors.deepGreen,
          inactiveThumbColor: AppColors.white,
          inactiveTrackColor: AppColors.deepGreen.withValues(alpha: 0.2),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
