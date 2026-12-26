import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';
import '../widgets/bag_progress.dart';
import '../widgets/item_tile.dart';
import 'add_item_screen.dart';
import 'trip_form_screen.dart';
import 'weather_screen.dart';

/// 06 Detail koper, 07 Detail koper - kosong, dan 17 Dialog hapus sesuai Figma.
class TripDetailScreen extends StatefulWidget {
  final int tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  String _kindFilter = 'semua'; // 'semua', 'bawaan', 'rencana'
  int? _selectedBagId; // null = tampilkan semua tas

  String _formatDateRange(Trip trip) =>
      formatIndonesianDateRange(trip.startDate, trip.endDate);

  Future<void> _showDeleteItemSheet(
    BuildContext context,
    Item item,
    String bagName,
  ) async {
    final useLbs = context.read<TripProvider>().useLbs;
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
                  'Hapus barang ini?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '${item.name} (${formatWeight(item.weightKg, useLbs: useLbs)}) akan dihapus dari $bagName.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: muted),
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
                          'Hapus',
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
      await context.read<TripProvider>().deleteItem(item);
    }
  }

  Future<void> _confirmDeleteTrip(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus perjalanan?'),
        content: Text(
          'Perjalanan "${trip.name}" beserta semua tas dan barang akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MuatinColors.redText,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<TripProvider>().deleteTrip(trip.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Future<void> _showEditBagDialog(BuildContext context, Bag bag) async {
    final limitController = TextEditingController(
      text: bag.limitKg.toStringAsFixed(0),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah batas ${bag.name}'),
        content: TextField(
          controller: limitController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Batas berat (kg)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      final parsed = double.tryParse(
        limitController.text.trim().replaceAll(',', '.'),
      );
      if (parsed != null && parsed > 0) {
        await context.read<TripProvider>().updateBag(
              bag.copyWith(limitKg: parsed),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final Trip? trip = provider.trips.cast<Trip?>().firstWhere(
          (t) => t?.id == widget.tripId,
          orElse: () => null,
        );

    if (trip == null) {
      return const Scaffold(
        body: Center(child: Text('Perjalanan tidak ditemukan.')),
      );
    }

    final bags = provider.bagsForTrip(widget.tripId);
    final useLbs = provider.useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    // Kumpulkan item sesuai tas terpilih
    final visibleBags = _selectedBagId == null
        ? bags
        : bags.where((b) => b.id == _selectedBagId).toList();

    final allItems = <Item>[];
    final removalIds = <int>{};
    for (final b in visibleBags) {
      if (b.id == null) continue;
      final bItems = provider.itemsForBag(b.id!);
      allItems.addAll(bItems);
      for (final s in TripProvider.saranBarangDikeluarkan(b, bItems)) {
        if (s.id != null) removalIds.add(s.id!);
      }
    }

    final filteredItems = allItems.where((item) {
      if (_kindFilter == 'bawaan') return !item.isPlannedBuy;
      if (_kindFilter == 'rencana') return item.isPlannedBuy;
      return true;
    }).toList();

    final defaultBag = _selectedBagId != null
        ? bags.cast<Bag?>().firstWhere(
              (b) => b?.id == _selectedBagId,
              orElse: () => bags.isNotEmpty ? bags.first : null,
            )
        : (bags.isNotEmpty ? bags.first : null);

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Contextual Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    MuatinCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _formatDateRange(trip),
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    MuatinCircleButton(
                      icon: Icons.wb_sunny_outlined,
                      tooltip: 'Cuaca & Saran',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WeatherScreen(trip: trip),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (val) async {
                        if (val == 'toggle_done') {
                          await provider.toggleTripCompleted(trip);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text(
                                  !trip.isCompleted
                                      ? 'Perjalanan ditandai selesai.'
                                      : 'Status selesai dibatalkan.',
                                ),
                              ),
                            );
                          }
                        } else if (val == 'edit') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TripFormScreen(trip: trip),
                            ),
                          );
                        } else if (val == 'delete') {
                          _confirmDeleteTrip(context, trip);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'toggle_done',
                          child: Text(
                            trip.isCompleted
                                ? 'Batalkan selesai'
                                : 'Tandai selesai',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit perjalanan'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Hapus perjalanan',
                            style: TextStyle(
                              color: MuatinColors.adaptiveRedText(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    // Status selesai banner / tombol cepat
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: trip.isFinished
                                    ? MuatinColors.greenBg
                                    : (isDark
                                        ? MuatinColors.darkCardBg
                                        : Colors.white),
                                foregroundColor: trip.isFinished
                                    ? MuatinColors.greenText
                                    : null,
                                side: BorderSide(
                                  color: trip.isFinished
                                      ? MuatinColors.mintPrimary
                                      : (isDark
                                          ? MuatinColors.darkCardBorder
                                          : MuatinColors.cardBorder),
                                ),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: () async {
                                await provider.toggleTripCompleted(trip);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        !trip.isCompleted
                                            ? 'Perjalanan ditandai selesai.'
                                            : 'Perjalanan kembali aktif.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                trip.isFinished
                                    ? Icons.check_circle_rounded
                                    : Icons.flag_outlined,
                                size: 18,
                              ),
                              label: Text(
                                trip.isFinished
                                    ? 'Perjalanan selesai (ketuk untuk ubah)'
                                    : 'Tandai perjalanan selesai',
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
                    // Bag cards side-by-side
                    if (bags.isNotEmpty) ...[
                      Row(
                        children: bags.take(2).map((bag) {
                          final items = bag.id != null
                              ? provider.itemsForBag(bag.id!)
                              : const <Item>[];
                          final total = TripProvider.totalBerat(items);
                          final status = TripProvider.status(bag, items);
                          final isSelected = _selectedBagId == bag.id;

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: bag == bags.first && bags.length > 1
                                    ? 8
                                    : 0,
                              ),
                              child: MuatinCard(
                                onTap: () {
                                  setState(() {
                                    _selectedBagId =
                                        isSelected ? null : bag.id;
                                  });
                                },
                                borderColor: isSelected
                                    ? MuatinColors.mintPrimary
                                    : null,
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          bag.typeLabel,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: muted,
                                          ),
                                        ),
                                        Semantics(
                                          button: true,
                                          label: 'Ubah batas ${bag.name}',
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () =>
                                                _showEditBagDialog(context, bag),
                                            child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Icon(
                                                Icons.edit_outlined,
                                                size: 16,
                                                color: muted,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${formatWeight(total, useLbs: useLbs)} / ${formatWeight(bag.limitKg, useLbs: useLbs, decimals: 0)}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    BagProgress(
                                      bag: bag,
                                      items: items,
                                      useLbs: useLbs,
                                      barHeight: 8,
                                    ),
                                    const SizedBox(height: 8),
                                    MuatinStatusPill(status: status),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (allItems.isEmpty) ...[
                      const SizedBox(height: 40),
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
                                Icons.luggage_outlined,
                                size: 58,
                                color: MuatinColors.mintPrimary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Belum ada barang di koper ini',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Catat barang bawaan atau rencana oleh-olehmu di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Text(
                        'Centang kotak untuk menandai sudah dikemas',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _KindChip(
                            label: 'Semua',
                            selected: _kindFilter == 'semua',
                            onTap: () => setState(() => _kindFilter = 'semua'),
                          ),
                          const SizedBox(width: 8),
                          _KindChip(
                            label: 'Bawaan',
                            selected: _kindFilter == 'bawaan',
                            onTap: () =>
                                setState(() => _kindFilter = 'bawaan'),
                          ),
                          const SizedBox(width: 8),
                          _KindChip(
                            label: 'Rencana beli',
                            selected: _kindFilter == 'rencana',
                            onTap: () =>
                                setState(() => _kindFilter = 'rencana'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (filteredItems.isEmpty)
                        MuatinCard(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: Text(
                              'Belum ada barang di kategori ini.',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ),
                        )
                      else
                        ...filteredItems.map((item) {
                          final parentBag = bags.firstWhere(
                            (b) => b.id == item.bagId,
                            orElse: () => bags.first,
                          );
                          return ItemTile(
                            item: item,
                            bagLabel: _selectedBagId == null
                                ? parentBag.typeLabel
                                : null,
                            useLbs: useLbs,
                            highlightRemoval:
                                item.id != null && removalIds.contains(item.id),
                            onTogglePacked: (_) =>
                                provider.toggleItemPacked(item),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddItemScreen(
                                    bag: parentBag,
                                    existingItem: item,
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _showDeleteItemSheet(
                              context,
                              item,
                              parentBag.name,
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),

              // Bottom CTA
              if (defaultBag != null)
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
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddItemScreen(bag: defaultBag),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Tambah barang',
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

class _KindChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _KindChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
            fontSize: 12,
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
