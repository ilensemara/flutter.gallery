import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../theme/muatin_theme.dart';
import '../../widgets/muatin_motion.dart';
import '../auth/login_screen.dart';
import '../settings_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

/// Widget avatar pengguna dengan dukungan foto kamera/galeri dan 4 preset bawaan.
class MuatinAvatar extends StatelessWidget {
  final int avatarIndex;
  final String? photoBase64;
  final double size;

  const MuatinAvatar({
    super.key,
    required this.avatarIndex,
    this.photoBase64,
    this.size = 76,
  });

  static const List<({Color bg, IconData icon, Color fg})> presets = [
    (bg: Color(0xFFD6EFF8), icon: Icons.face_3_rounded, fg: Color(0xFF14342B)),
    (bg: Color(0xFFDDF3E6), icon: Icons.face_6_rounded, fg: Color(0xFF17623F)),
    (bg: Color(0xFFFDF0D3), icon: Icons.luggage_rounded, fg: Color(0xFF7A4B05)),
    (bg: Color(0xFFE7E2F8), icon: Icons.flight_takeoff_rounded, fg: Color(0xFF3E2C7A)),
  ];

  @override
  Widget build(BuildContext context) {
    final p = presets[avatarIndex.clamp(0, presets.length - 1)];
    final hasPhoto = photoBase64 != null && photoBase64!.isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: MuatinColors.forestDark.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: hasPhoto
          ? ClipOval(
              child: Image.memory(
                base64Decode(photoBase64!),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Icon(p.icon, size: size * 0.52, color: p.fg),
              ),
            )
          : Icon(p.icon, size: size * 0.52, color: p.fg),
    );
  }
}

/// 24 Profil & 27 Dialog keluar sesuai desain Figma Muatin.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showLogoutSheet(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final muted =
            isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? MuatinColors.darkCardBg : MuatinColors.cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Keluar dari akun?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Data perjalanan dan bagasimu tetap tersimpan lokal di perangkat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: MuatinColors.cardBorder),
                        ),
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: MuatinColors.redText,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Keluar',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthProvider>().logout();
      Navigator.of(context).pushAndRemoveUntil(
        MuatinPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tentang Muatin'),
        content: const Text(
          'Muatin v1.0.0\n"Muatin dulu, baru beli."\n\nAplikasi penghitung sisa kapasitas bagasi sebelum berbelanja, lengkap dengan simulasi berat dan saran bawaan berbasis cuaca.',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MuatinColors.mintPrimary,
              foregroundColor: MuatinColors.forestDark,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tripProvider = context.watch<TripProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    // Hitung statistik perjalanan, total barang, dan rata-rata terisi
    final trips = tripProvider.trips;
    var totalItems = 0;
    var ratioSum = 0.0;
    var bagCount = 0;
    for (final trip in trips) {
      if (trip.id == null) continue;
      final bags = tripProvider.bagsForTrip(trip.id!);
      for (final bag in bags) {
        if (bag.id == null) continue;
        final items = tripProvider.itemsForBag(bag.id!);
        totalItems += items.length;
        if (bag.limitKg > 0) {
          ratioSum += (TripProvider.totalBerat(items) / bag.limitKg).clamp(
            0.0,
            1.5,
          );
          bagCount++;
        }
      }
    }
    final avgPct = bagCount > 0 ? ((ratioSum / bagCount) * 100).round() : 0;

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    MuatinCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    MuatinFadeSlideIn(
                      index: 0,
                      child: Column(
                        children: [
                          Hero(
                            tag: 'user_avatar',
                            child: MuatinAvatar(
                              avatarIndex: auth.currentUser?.avatarIndex ?? 0,
                              photoBase64: auth.currentUser?.photoBase64,
                              size: 80,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            auth.displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            auth.displayEmail,
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats card
                    MuatinFadeSlideIn(
                      index: 1,
                      child: MuatinCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatColumn(
                                value: '${trips.length}',
                                label: 'Perjalanan',
                                muted: muted,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: isDark
                                  ? MuatinColors.darkCardBorder
                                  : MuatinColors.cardBorder,
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '$totalItems',
                                label: 'Barang',
                                muted: muted,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: isDark
                                  ? MuatinColors.darkCardBorder
                                  : MuatinColors.cardBorder,
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '$avgPct%',
                                label: 'Rata-rata terisi',
                                muted: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (!auth.isLoggedIn) ...[
                      MuatinFadeSlideIn(
                        index: 2,
                        child: MuatinCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              const Text(
                                'Masuk untuk menyimpan profilmu',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Kamu sedang menggunakan mode tamu.',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: MuatinColors.mintPrimary,
                                    foregroundColor: MuatinColors.forestDark,
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: () {
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MuatinPageRoute(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  child: const Text(
                                    'Masuk / Daftar',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Menu list card
                    MuatinFadeSlideIn(
                      index: 2,
                      child: MuatinCard(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            if (auth.isLoggedIn) ...[
                              _ProfileMenuTile(
                                icon: Icons.person_outline_rounded,
                                title: 'Ubah profil',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MuatinPageRoute(
                                      builder: (_) =>
                                          const EditProfileScreen(),
                                    ),
                                  );
                                },
                              ),
                              const Divider(height: 1, indent: 52),
                            ],
                            _ProfileMenuTile(
                              icon: Icons.settings_outlined,
                              title: 'Pengaturan',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MuatinPageRoute(
                                    builder: (_) => const SettingsScreen(),
                                  ),
                                );
                              },
                            ),
                            if (auth.isLoggedIn) ...[
                              const Divider(height: 1, indent: 52),
                              _ProfileMenuTile(
                                icon: Icons.lock_outline_rounded,
                                title: 'Ganti password',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MuatinPageRoute(
                                      builder: (_) =>
                                          const ChangePasswordScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                            const Divider(height: 1, indent: 52),
                            _ProfileMenuTile(
                              icon: Icons.info_outline_rounded,
                              title: 'Tentang Muatin',
                              onTap: () => _showAboutDialog(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (auth.isLoggedIn)
                      MuatinFadeSlideIn(
                        index: 3,
                        child: Center(
                          child: TextButton(
                            onPressed: () => _showLogoutSheet(context),
                            child: Text(
                              'Keluar',
                              style: TextStyle(
                                color: MuatinColors.adaptiveRedText(context),
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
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
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color muted;

  const _StatColumn({
    required this.value,
    required this.label,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: muted),
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}
