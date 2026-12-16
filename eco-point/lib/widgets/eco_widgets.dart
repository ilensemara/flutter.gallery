import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Tombol kembali kotak putih sudut membulat 12px sesuai desain Figma (41x41)
class EcoBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const EcoBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap ?? () => Navigator.maybePop(context),
      child: Container(
        width: 41,
        height: 41,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

/// Baris tombol sosial (Facebook, Google, Apple) memakai SVG asli dari Figma
class EcoSocialLoginRow extends StatelessWidget {
  final String dividerText;
  final void Function(String provider) onSocialTap;

  const EcoSocialLoginRow({
    super.key,
    required this.dividerText,
    required this.onSocialTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Divider(color: AppColors.border, thickness: 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                dividerText,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGray,
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: AppColors.border, thickness: 1),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _SocialButton(
                assetPath: 'assets/images/ic_facebook.svg',
                onTap: () => onSocialTap('Facebook'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SocialButton(
                assetPath: 'assets/images/ic_google.svg',
                onTap: () => onSocialTap('Google'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SocialButton(
                assetPath: 'assets/images/ic_apple.svg',
                onTap: () => onSocialTap('Apple'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback onTap;

  const _SocialButton({required this.assetPath, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: SvgPicture.asset(
            assetPath,
            width: 26,
            height: 26,
          ),
        ),
      ),
    );
  }
}

/// TextField bergaya Figma EcoPoin (#F7F8F9, border #E8ECF4, radius 8)
class EcoTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const EcoTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 15,
        color: AppColors.textDark,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 15,
          color: AppColors.textHint,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              const BorderSide(color: AppColors.primaryGreen, width: 1.5),
        ),
      ),
    );
  }
}

/// Avatar bundar/squircle yang mendukung aset lokal maupun URL API (dengan fallback CORS proxy)
class EcoAvatar extends StatelessWidget {
  final String? localAsset;
  final String? networkUrl;
  final double size;
  final double borderRadius;

  const EcoAvatar({
    super.key,
    this.localAsset,
    this.networkUrl,
    this.size = 56,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (networkUrl != null && networkUrl!.isNotEmpty) {
      child = Image.network(
        networkUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.network(
          EcoApiService.corsProxyImageUrl(networkUrl!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      );
    } else if (localAsset != null && localAsset!.isNotEmpty) {
      child = Image.asset(
        localAsset!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else {
      child = _fallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      color: AppColors.onboardingMint,
      child: Icon(Icons.person, color: AppColors.primaryGreen, size: size * 0.5),
    );
  }
}

/// Floating Bottom Navigation Bar sesuai komponen Navigasi di Figma
class EcoFloatingBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onScanTap;
  final UserRole role;

  const EcoFloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onScanTap,
    this.role = UserRole.mitra,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SizedBox(
        height: 70,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Pill putih
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF07041A).withValues(alpha: 0.10),
                    blurRadius: 30,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navIcon(
                    icon: Icons.home_rounded,
                    selected: currentIndex == 0,
                    tooltip: 'Home',
                    onTap: () => onSelectTab(0),
                  ),
                  _navIcon(
                    icon: Icons.pie_chart_rounded,
                    selected: currentIndex == 1,
                    tooltip: 'Transaksi',
                    onTap: () => onSelectTab(1),
                  ),
                  const SizedBox(width: 56), // Ruang untuk tombol Scan/QR di tengah
                  _navIcon(
                    icon: Icons.account_balance_wallet_rounded,
                    selected: currentIndex == 2,
                    tooltip: role == UserRole.mitra ? 'Nasabah' : 'Keuangan',
                    onTap: () => onSelectTab(2),
                  ),
                  _navIcon(
                    icon: Icons.person_rounded,
                    selected: currentIndex == 3,
                    tooltip: 'Profile',
                    onTap: () => onSelectTab(3),
                  ),
                ],
              ),
            ),
            // Tombol Scan QR / Qr Code hijau tua di tengah (#09703E)
            Positioned(
              top: 8,
              child: GestureDetector(
                onTap: onScanTap,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.deepGreen,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepGreen.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    role == UserRole.mitra
                        ? Icons.qr_code_scanner_rounded
                        : Icons.qr_code_2_rounded,
                    color: AppColors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navIcon({
    required IconData icon,
    required bool selected,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 26,
        color: selected
            ? AppColors.deepGreen
            : AppColors.textDeep.withValues(alpha: 0.18),
      ),
    );
  }
}

/// Tombol badge ringkas untuk berpindah POV (Mitra / Nasabah / Pembeli) dengan 1 ketukan
class EcoRoleBadgeButton extends StatelessWidget {
  const EcoRoleBadgeButton({super.key});

  static void showRoleSwitcherSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        final store = EcoStore.instance;
        final roles = [
          (
            role: UserRole.mitra,
            title: 'Menu Mitra',
            subtitle: 'Kelola nasabah, setor sampah, keuangan & harga',
            icon: Icons.storefront_rounded,
          ),
          (
            role: UserRole.nasabah,
            title: 'Menu Nasabah',
            subtitle: 'Lihat saldo, total sampah, lokasi mitra & QR Code',
            icon: Icons.recycling_rounded,
          ),
          (
            role: UserRole.pembeli,
            title: 'Menu Pembeli',
            subtitle: 'Belanja magot, pupuk organik, pelet & kompos',
            icon: Icons.shopping_bag_rounded,
          ),
        ];

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
                'Pilih Tampilan POV EcoPoin',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDeep,
                ),
              ),
              const SizedBox(height: 12),
              ...roles.map((item) {
                final selected = store.activeRole == item.role;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.softMintCard
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          selected ? AppColors.deepGreen : Colors.transparent,
                      width: 1.4,
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.deepGreen
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: selected
                            ? AppColors.limeYellow
                            : AppColors.deepGreen,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: selected
                            ? AppColors.deepGreen
                            : AppColors.textDeep,
                      ),
                    ),
                    subtitle: Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textGray,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.deepGreen,
                          )
                        : const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textGray,
                          ),
                    onTap: () {
                      store.setRole(item.role);
                      Navigator.pop(ctx);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = EcoStore.instance.activeRole;
    return InkWell(
      onTap: () => showRoleSwitcherSheet(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.softMintCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.deepGreen.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              role.label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.deepGreen,
            ),
          ],
        ),
      ),
    );
  }
}
