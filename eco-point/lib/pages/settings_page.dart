import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'pengaturan_harga_page.dart';

/// Halaman Settings / Pengaturan Pengguna sesuai desain Figma
/// Mendukung header putih ("Pengaturan Pengguna") maupun header hijau gelap ("settings")
class SettingsPage extends StatelessWidget {
  final bool showWhiteHeader;

  const SettingsPage({super.key, this.showWhiteHeader = false});

  void _showInfo(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Menu "$title" dibuka.'),
        backgroundColor: AppColors.deepGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        return Scaffold(
          backgroundColor: showWhiteHeader
              ? AppColors.primaryGreen
              : AppColors.darkGreenBg,
          body: SafeArea(
            child: Column(
              children: [
                if (showWhiteHeader)
                  // Header putih "Pengaturan Pengguna" sesuai Figma Menu Mitra/Nasabah/Pembeli
                  Container(
                    color: AppColors.white,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                    child: const Row(
                      children: [
                        EcoBackButton(),
                        SizedBox(width: 20),
                        Expanded(
                          child: Text(
                            'Pengaturan Pengguna',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!showWhiteHeader) ...[
                          // Header gelap "settings" sesuai Figma PROFILE -> Settings
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: InkWell(
                                  onTap: () => Navigator.pop(context),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: AppColors.darkGreenBg,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              const Text(
                                'settings',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                        ],

                        // Pintasan Pengaturan Harga khusus POV Mitra
                        if (store.activeRole == UserRole.mitra) ...[
                          const Text(
                            'Mitra',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _arrowTile(
                            icon: Icons.payments_rounded,
                            label: 'Pengaturan Harga Sampah',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PengaturanHargaPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 28),
                        ],

                        const Text(
                          'Security',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _arrowTile(
                          icon: Icons.verified_user_rounded,
                          label: 'Change PIN',
                          onTap: () => _showInfo(context, 'Change PIN'),
                        ),
                        const SizedBox(height: 18),
                        _arrowTile(
                          icon: Icons.vpn_key_rounded,
                          label: 'Change Password',
                          onTap: () => _showInfo(context, 'Change Password'),
                        ),
                        const SizedBox(height: 18),
                        _arrowTile(
                          icon: Icons.fingerprint_rounded,
                          label: 'Change fingerprint',
                          onTap: () => _showInfo(context, 'Change fingerprint'),
                        ),
                        const SizedBox(height: 18),
                        _switchTile(
                          icon: Icons.credit_card_rounded,
                          label: 'Turn Off Card',
                          value: store.turnOffCard,
                          onChanged: (v) {
                            store.turnOffCard = v;
                            store.setSession(store.session);
                          },
                        ),
                        const SizedBox(height: 34),

                        const Text(
                          'Language',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _arrowTile(
                          icon: Icons.translate_rounded,
                          label: 'Change Language',
                          onTap: () => _showInfo(context, 'Change Language'),
                        ),
                        const SizedBox(height: 34),

                        const Text(
                          'Other',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _switchTile(
                          icon: Icons.brush_rounded,
                          label: 'Dark Theme',
                          value: store.darkTheme,
                          onChanged: (v) {
                            store.darkTheme = v;
                            store.setSession(store.session);
                          },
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

  Widget _iconBox(IconData icon) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.limeYellow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: AppColors.deepGreen, size: 24),
    );
  }

  Widget _arrowTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          _iconBox(icon),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.white,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        _iconBox(icon),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppColors.white,
          activeTrackColor: AppColors.limeYellow.withValues(alpha: 0.7),
          inactiveThumbColor: AppColors.white,
          inactiveTrackColor: AppColors.white.withValues(alpha: 0.25),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
