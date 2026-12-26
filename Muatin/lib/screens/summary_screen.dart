import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';

/// 15 Ringkasan (Boarding-pass style + circular capacity + checklist) sesuai Figma.
class SummaryScreen extends StatelessWidget {
  final Trip trip;

  const SummaryScreen({super.key, required this.trip});

  String _formatDateRange(Trip trip) =>
      formatIndonesianDateRange(trip.startDate, trip.endDate);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final useLbs = provider.useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    final bags = trip.id != null ? provider.bagsForTrip(trip.id!) : <Bag>[];
    final bagasiBag = bags.cast<Bag?>().firstWhere(
          (b) => b?.type == Bag.typeBagasi,
          orElse: () => bags.isNotEmpty ? bags.first : null,
        );
    final kabinBag = bags.cast<Bag?>().firstWhere(
          (b) => b?.type == Bag.typeKabin,
          orElse: () => bags.length > 1 ? bags[1] : null,
        );

    final allItems = trip.id != null
        ? provider.allItemsForTrip(trip.id!)
        : <Item>[];
    final packedCount = allItems.where((i) => i.isPacked).length;

    final bagasiItems = bagasiBag?.id != null
        ? provider.itemsForBag(bagasiBag!.id!)
        : const <Item>[];
    final bagasiTotal = TripProvider.totalBerat(bagasiItems);
    final bagasiLimit = bagasiBag?.limitKg ?? 20.0;
    final bagasiRatio = bagasiLimit > 0
        ? (bagasiTotal / bagasiLimit).clamp(0.0, 1.0)
        : 0.0;
    final bagasiPct = (bagasiRatio * 100).round();
    final bagasiStatus = bagasiBag != null
        ? TripProvider.status(bagasiBag, bagasiItems)
        : 'aman';

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Header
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
                      'Ringkasan',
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
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    // Boarding-pass style card
                    MuatinCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                trip.name,
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                              Text(
                                _formatDateRange(trip),
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Menuju ${trip.destination}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.flight_takeoff_rounded,
                                color: MuatinColors.mintPrimary,
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(height: 1),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Batas bagasi',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    Text(
                                      formatWeight(
                                        bagasiLimit,
                                        useLbs: useLbs,
                                        decimals: 0,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Batas kabin',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    Text(
                                      formatWeight(
                                        kabinBag?.limitKg ?? 7.0,
                                        useLbs: useLbs,
                                        decimals: 0,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Circular progress & Total items row
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: MuatinCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                SizedBox(
                                  width: 76,
                                  height: 76,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        value: bagasiRatio,
                                        strokeWidth: 8,
                                        backgroundColor:
                                            MuatinColors.cardBorder,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          bagasiStatus == 'kelebihan'
                                              ? MuatinColors.redBar
                                              : bagasiStatus == 'hampir penuh'
                                                  ? MuatinColors.amberBar
                                                  : MuatinColors.greenBar,
                                        ),
                                      ),
                                      Text(
                                        '$bagasiPct%',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Bagasi $bagasiPct% terpakai',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                                const SizedBox(height: 6),
                                MuatinStatusPill(status: bagasiStatus),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MuatinCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total barang',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${allItems.length} item',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${formatWeight(TripProvider.totalBerat(allItems), useLbs: useLbs)} total berat semua tas',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),
                    const SizedBox(height: 14),

                    // Checklist pengemasan
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Checklist\npengemasan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                '$packedCount dari ${allItems.length} sudah dikemas',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(9999),
                            child: LinearProgressIndicator(
                              value: allItems.isEmpty
                                  ? 0
                                  : packedCount / allItems.length,
                              minHeight: 8,
                              backgroundColor: MuatinColors.cardBorder,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                MuatinColors.mintPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (allItems.isEmpty)
                            Text(
                              'Belum ada barang untuk dikemas.',
                              style: TextStyle(fontSize: 13, color: muted),
                            )
                          else
                            ...allItems.map(
                              (item) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Checkbox(
                                  value: item.isPacked,
                                  activeColor: MuatinColors.mintPrimary,
                                  onChanged: (_) =>
                                      provider.toggleItemPacked(item),
                                ),
                                title: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    decoration: item.isPacked
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                trailing: Text(
                                  formatWeight(item.weightKg, useLbs: useLbs),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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

              // Share CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: MuatinColors.mintPrimary,
                      foregroundColor: MuatinColors.forestDark,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      final lines = <String>[
                        'Muatin • ${trip.name} (${trip.destination})',
                        'Tanggal: ${_formatDateRange(trip)}',
                        'Barang (${allItems.length}):',
                        ...allItems.map(
                          (i) =>
                              '- [${i.isPacked ? "x" : " "}] ${i.name} (${formatWeight(i.weightKg, useLbs: useLbs)})',
                        ),
                      ];
                      await Clipboard.setData(
                        ClipboardData(text: lines.join('\n')),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text(
                              'Daftar barang disalin ke clipboard!',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.share_outlined),
                    label: const Text(
                      'Bagikan daftar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
