import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/trip.dart';
import '../providers/auth_provider.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';
import '../widgets/bag_progress.dart';
import '../widgets/muatin_motion.dart';
import 'profile/profile_screen.dart';
import 'summary_screen.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';

/// 02 Beranda sesuai desain Figma Muatin.
class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  String _formatDateRange(Trip trip) =>
      formatIndonesianDateRange(trip.startDate, trip.endDate);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<TripProvider>();
    final activeTrip = provider.activeTrip;
    final useLbs = provider.useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    final bags = activeTrip?.id != null
        ? provider.bagsForTrip(activeTrip!.id!)
        : <Bag>[];

    final bagasiBag = bags.cast<Bag?>().firstWhere(
          (b) => b?.type == Bag.typeBagasi,
          orElse: () => bags.isNotEmpty ? bags.first : null,
        );
    final kabinBag = bags.cast<Bag?>().firstWhere(
          (b) => b?.type == Bag.typeKabin,
          orElse: () => bags.length > 1 ? bags[1] : null,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Header with greeting & profile button
        MuatinFadeSlideIn(
          index: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${auth.greetingName}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    'Muatin dulu, baru beli.',
                    style: TextStyle(fontSize: 15, color: muted),
                  ),
                ],
              ),
              Semantics(
                button: true,
                label: 'Profil',
                child: MuatinPressable(
                  onTap: () {
                    Navigator.push(
                      context,
                      MuatinPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Hero(
                    tag: 'user_avatar',
                    child: MuatinAvatar(
                      avatarIndex: auth.currentUser?.avatarIndex ?? 0,
                      size: 44,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        if (provider.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (activeTrip == null)
          MuatinCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: MuatinColors.bgTop,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.luggage_outlined,
                    size: 44,
                    color: MuatinColors.mintPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Belum ada perjalanan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Buat perjalanan pertamamu dan mulai hitung sisa kapasitas bagasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: MuatinColors.mintPrimary,
                    foregroundColor: MuatinColors.forestDark,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripFormScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Buat perjalanan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          )
        else ...[
          // Ringkasan kapasitas: Bagasi & Kabin side by side
          Row(
            children: [
              Expanded(
                child: _CapacityCard(
                  title: bagasiBag?.name ?? 'Bagasi',
                  bag: bagasiBag,
                  items: bagasiBag?.id != null
                      ? provider.itemsForBag(bagasiBag!.id!)
                      : const [],
                  useLbs: useLbs,
                  onTap: bagasiBag != null
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TripDetailScreen(tripId: activeTrip.id!),
                            ),
                          );
                        }
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CapacityCard(
                  title: kabinBag?.name ?? 'Kabin',
                  bag: kabinBag,
                  items: kabinBag?.id != null
                      ? provider.itemsForBag(kabinBag!.id!)
                      : const [],
                  useLbs: useLbs,
                  onTap: kabinBag != null
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TripDetailScreen(tripId: activeTrip.id!),
                            ),
                          );
                        }
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Active Trip Card with Illustration
          Container(
            decoration: BoxDecoration(
              color: isDark ? MuatinColors.darkCardBg : MuatinColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder,
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: MuatinColors.forestDark.withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                        spreadRadius: -4,
                      ),
                    ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DestinationBanner(destination: activeTrip.destination),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeTrip.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDateRange(activeTrip),
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: MuatinColors.mintPrimary,
                          foregroundColor: MuatinColors.forestDark,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TripDetailScreen(tripId: activeTrip.id!),
                            ),
                          );
                        },
                        child: const Text(
                          'Buka koper',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section Pintasan
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Pintasan',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ShortcutCard(
                  icon: Icons.add_rounded,
                  label: 'Tambah barang',
                  onTap: () => onNavigateTab?.call(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ShortcutCard(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Cuaca',
                  onTap: () => onNavigateTab?.call(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ShortcutCard(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Ringkasan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SummaryScreen(trip: activeTrip),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CapacityCard extends StatelessWidget {
  final String title;
  final Bag? bag;
  final List items;
  final bool useLbs;
  final VoidCallback? onTap;

  const _CapacityCard({
    required this.title,
    required this.bag,
    required this.items,
    required this.useLbs,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    if (bag == null) {
      return MuatinCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '-',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            Text(
              'Belum diatur',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
      );
    }

    final typedItems = items.cast<dynamic>();
    final itemList = typedItems.map((e) => e).toList();
    final sisa = TripProvider.sisaBagasi(bag!, itemList.cast());
    final status = TripProvider.status(bag!, itemList.cast());

    return MuatinCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sisa >= 0
                ? formatWeight(sisa, useLbs: useLbs)
                : '-${formatWeight(-sisa, useLbs: useLbs)}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: sisa < 0 ? MuatinColors.adaptiveRedText(context) : null,
            ),
          ),
          Text(
            'sisa dari ${formatWeight(bag!.limitKg, useLbs: useLbs, decimals: 0)}',
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 12),
          BagProgress(bag: bag!, items: itemList.cast(), useLbs: useLbs),
          const SizedBox(height: 10),
          MuatinStatusPill(status: status),
        ],
      ),
    );
  }
}

class _DestinationBanner extends StatelessWidget {
  final String destination;

  const _DestinationBanner({required this.destination});

  @override
  Widget build(BuildContext context) {
    final asset = destinationAssetFor(destination);
    if (asset != null) {
      return SizedBox(
        height: 120,
        width: double.infinity,
        child: Image.asset(asset, fit: BoxFit.cover),
      );
    }
    return Container(
      height: 120,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFCDEEF9), Color(0xFFE0F5EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.landscape_rounded,
              size: 40,
              color: MuatinColors.mintPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              destination,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: MuatinColors.forestDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MuatinCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? MuatinColors.darkBgTop
                  : MuatinColors.bgTop.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDark
                  ? MuatinColors.mintPrimary
                  : MuatinColors.forestDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
