import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';
import '../widgets/bag_progress.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';

/// 03 Perjalanan - daftar & 04 Perjalanan - kosong sesuai desain Figma.
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  String _filter = 'semua'; // 'semua', 'akan_datang', 'selesai'

  String _formatDateRange(Trip trip) =>
      formatIndonesianDateRange(trip.startDate, trip.endDate);

  List<Trip> _applyFilter(List<Trip> trips) {
    switch (_filter) {
      case 'akan_datang':
        return trips.where((t) => !t.isFinished).toList();
      case 'selesai':
        return trips.where((t) => t.isFinished).toList();
      case 'semua':
      default:
        return trips;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final allTrips = provider.trips;
    final filtered = _applyFilter(allTrips);
    final useLbs = provider.useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Daftar perjalanan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (allTrips.isNotEmpty)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: MuatinColors.mintPrimary,
                  foregroundColor: MuatinColors.forestDark,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TripFormScreen()),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Baru',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),

        if (allTrips.isEmpty) ...[
          const SizedBox(height: 48),
          Center(
            child: Column(
              children: [
                Container(
                  width: 140,
                  height: 110,
                  decoration: BoxDecoration(
                    color: isDark
                        ? MuatinColors.darkCardBg
                        : const Color(0xFFD6EFF8),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.luggage_rounded,
                    size: 64,
                    color: MuatinColors.mintPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Belum ada perjalanan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Buat perjalanan pertamamu dan mulai hitung sisa bagasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: MuatinColors.mintPrimary,
                    foregroundColor: MuatinColors.forestDark,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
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
                  child: const Text(
                    'Buat perjalanan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // Filter pills
          Row(
            children: [
              _FilterChipPill(
                label: 'Semua',
                selected: _filter == 'semua',
                onTap: () => setState(() => _filter = 'semua'),
              ),
              const SizedBox(width: 8),
              _FilterChipPill(
                label: 'Akan datang',
                selected: _filter == 'akan_datang',
                onTap: () => setState(() => _filter = 'akan_datang'),
              ),
              const SizedBox(width: 8),
              _FilterChipPill(
                label: 'Selesai',
                selected: _filter == 'selesai',
                onTap: () => setState(() => _filter = 'selesai'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (filtered.isEmpty)
            MuatinCard(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Tidak ada perjalanan pada filter ini.',
                  style: TextStyle(color: muted),
                ),
              ),
            )
          else
            ...filtered.map((trip) {
              final bags = trip.id != null
                  ? provider.bagsForTrip(trip.id!)
                  : <Bag>[];
              final mainBag = bags.cast<Bag?>().firstWhere(
                    (b) => b?.type == Bag.typeBagasi,
                    orElse: () => bags.isNotEmpty ? bags.first : null,
                  );
              final items = mainBag?.id != null
                  ? provider.itemsForBag(mainBag!.id!)
                  : const [];
              final status = mainBag != null
                  ? TripProvider.status(mainBag, items.cast())
                  : 'aman';
              final sisa = mainBag != null
                  ? TripProvider.sisaBagasi(mainBag, items.cast())
                  : 0.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? MuatinColors.darkCardBg
                        : MuatinColors.cardBg,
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
                              color: MuatinColors.forestDark.withValues(
                                alpha: 0.06,
                              ),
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
                      DestinationBanner(
                        destination: trip.destination,
                        imageUrl: trip.imageUrl,
                        height: 112,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        trip.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        _formatDateRange(trip),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    if (trip.isFinished)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: MuatinColors.greenBg,
                                          borderRadius: BorderRadius.circular(
                                            9999,
                                          ),
                                        ),
                                        child: const Text(
                                          '✓ Selesai',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: MuatinColors.greenText,
                                          ),
                                        ),
                                      ),
                                    MuatinStatusPill(status: status),
                                  ],
                                ),
                              ],
                            ),
                            if (mainBag != null) ...[
                              const SizedBox(height: 12),
                              BagProgress(
                                bag: mainBag,
                                items: items.cast(),
                                useLbs: useLbs,
                              ),
                              const SizedBox(height: 12),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    mainBag == null
                                        ? '${bags.length} tas'
                                        : sisa >= 0
                                            ? 'Sisa ${formatWeight(sisa, useLbs: useLbs)} dari ${formatWeight(mainBag.limitKg, useLbs: useLbs, decimals: 0)}'
                                            : 'Kelebihan ${formatWeight(-sisa, useLbs: useLbs)} dari ${formatWeight(mainBag.limitKg, useLbs: useLbs, decimals: 0)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: sisa < 0
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: sisa < 0
                                          ? MuatinColors.adaptiveRedText(context)
                                          : muted,
                                    ),
                                  ),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    shape: const StadiumBorder(),
                                    side: BorderSide(
                                      color: isDark
                                          ? MuatinColors.darkCardBorder
                                          : MuatinColors.cardBorder,
                                    ),
                                    backgroundColor: isDark
                                        ? MuatinColors.darkBgTop
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                  ),
                                  onPressed: () {
                                    provider.setActiveTrip(trip.id!);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            TripDetailScreen(tripId: trip.id!),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Buka koper',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? MuatinColors.mintPrimary
              : (isDark ? MuatinColors.darkCardBg : Colors.white),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected
                ? MuatinColors.mintPrimary
                : (isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? MuatinColors.forestDark
                : (isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted),
          ),
        ),
      ),
    );
  }
}
