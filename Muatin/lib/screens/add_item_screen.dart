import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';
import '../widgets/bag_progress.dart';

/// 08-11 Cek berat barang & 12 Ubah barang sesuai desain Figma.
class AddItemScreen extends StatefulWidget {
  final Bag bag;
  final Item? existingItem;
  final bool embeddedInTab;

  const AddItemScreen({
    super.key,
    required this.bag,
    this.existingItem,
    this.embeddedInTab = false,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  late Bag _selectedBag;
  double _unitWeightKg = 0.5;
  int _quantity = 1;
  bool _isPlannedBuy = true;
  int _priority = Item.priorityKalauAdaSisa;

  String? _nameError;
  bool _isSaving = false;
  bool _simulationToastShown = false;

  bool get _isEdit => widget.existingItem != null;

  static const List<({String label, double kg})> _weightPresets = [
    (label: '250 g', kg: 0.25),
    (label: '0,5 kg', kg: 0.5),
    (label: '1,0 kg', kg: 1.0),
    (label: '3,5 kg', kg: 3.5),
  ];

  @override
  void initState() {
    super.initState();
    _selectedBag = widget.bag;
    final item = widget.existingItem;
    if (item != null) {
      _nameController.text = item.name;
      _unitWeightKg = item.weightKg;
      _priority = item.priority;
      _isPlannedBuy = item.isPlannedBuy;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  double get _totalInputKg => _unitWeightKg * _quantity;

  Future<void> _save({required bool simulateOnly}) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Isi nama barang dulu');
      return;
    }
    setState(() => _nameError = null);

    if (simulateOnly) {
      setState(() => _simulationToastShown = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Simulasi saja — barang tidak disimpan ke koper.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final provider = context.read<TripProvider>();
      if (_isEdit) {
        await provider.updateItem(
          widget.existingItem!.copyWith(
            bagId: _selectedBag.id!,
            name: name,
            weightKg: _totalInputKg,
            priority: _priority,
            isPlannedBuy: _isPlannedBuy,
          ),
        );
      } else {
        await provider.addItem(
          Item(
            bagId: _selectedBag.id!,
            name: _quantity > 1 ? '$name (x$_quantity)' : name,
            weightKg: _totalInputKg,
            priority: _priority,
            isPlannedBuy: _isPlannedBuy,
          ),
        );
      }

      if (!mounted) return;
      if (widget.embeddedInTab) {
        _nameController.clear();
        setState(() {
          _quantity = 1;
          _unitWeightKg = 0.5;
          _simulationToastShown = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('"$name" tersimpan ke ${_selectedBag.name}.'),
          ),
        );
      } else {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteCurrent() async {
    if (!_isEdit) return;
    final useLbs = context.read<TripProvider>().useLbs;
    final item = widget.existingItem!;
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
                  '${item.name} (${formatWeight(item.weightKg, useLbs: useLbs)}) akan dihapus dari ${_selectedBag.name}.',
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
    if (confirmed == true && mounted) {
      await context.read<TripProvider>().deleteItem(item);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final useLbs = provider.useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    final bags = provider.bagsForTrip(_selectedBag.tripId);
    if (bags.isNotEmpty && !bags.any((b) => b.id == _selectedBag.id)) {
      _selectedBag = bags.first;
    }

    final allItems = _selectedBag.id != null
        ? provider.itemsForBag(_selectedBag.id!)
        : const <Item>[];
    final baseItems = _isEdit
        ? allItems.where((i) => i.id != widget.existingItem!.id).toList()
        : allItems;

    final simulatedExtra = _totalInputKg;
    final totalAfter = TripProvider.totalBerat(baseItems) + simulatedExtra;
    final sisaAfter = TripProvider.sisaSetelahBeli(
      _selectedBag,
      baseItems,
      simulatedExtra,
    );
    final statusAfter = TripProvider.statusSetelahBeli(
      _selectedBag,
      baseItems,
      simulatedExtra,
    );
    final saranKeluar = TripProvider.saranBarangDikeluarkan(
      _selectedBag,
      baseItems,
      beratBaru: simulatedExtra,
    );

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        // Header
        if (_isEdit || !widget.embeddedInTab)
          Row(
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
                      _isEdit ? 'Ubah barang' : 'Cek berat barang',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!_isEdit)
                      Text(
                        'Simulasikan sebelum masuk koper atau dibeli.',
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                  ],
                ),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cek berat barang',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                'Simulasikan sebelum masuk koper atau dibeli.',
                style: TextStyle(fontSize: 14, color: muted),
              ),
            ],
          ),
        const SizedBox(height: 16),

        // Top Live Result Card (08/09/10 Cek berat)
        if (!_isEdit) ...[
          MuatinCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      sisaAfter < 0
                          ? 'Kelebihan jika beli ini'
                          : 'Sisa bagasi setelah beli ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: sisaAfter < 0
                            ? MuatinColors.adaptiveRedText(context)
                            : muted,
                      ),
                    ),
                    MuatinStatusPill(status: statusAfter),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  sisaAfter >= 0
                      ? formatWeight(sisaAfter, useLbs: useLbs)
                      : 'Kelebihan ${formatWeight(-sisaAfter, useLbs: useLbs)}',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: sisaAfter < 0
                        ? MuatinColors.adaptiveRedText(context)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                BagProgress(
                  bag: _selectedBag,
                  items: baseItems,
                  simulatedExtraKg: simulatedExtra,
                  useLbs: useLbs,
                  barHeight: 12,
                ),
                const SizedBox(height: 8),
                Text(
                  'Terpakai ${formatWeight(totalAfter, useLbs: useLbs)} dari ${formatWeight(_selectedBag.limitKg, useLbs: useLbs, decimals: 0)}',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                if (saranKeluar.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MuatinColors.redBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Saran keluarkan: ${saranKeluar.first.name} (${formatWeight(saranKeluar.first.weightKg, useLbs: useLbs)})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: MuatinColors.redText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: MuatinColors.forestDark,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            side: const BorderSide(
                              color: MuatinColors.cardBorder,
                            ),
                          ),
                          onPressed: () =>
                              provider.deleteItem(saranKeluar.first),
                          child: const Text(
                            'Keluarkan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_simulationToastShown) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Mode simulasi aktif — data belum disimpan.',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MuatinColors.mintPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Form Card
        MuatinCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nama barang',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                decoration: InputDecoration(
                  hintText: 'Contoh: Oleh-oleh mochi',
                  filled: true,
                  fillColor: isDark ? MuatinColors.darkBgTop : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: _nameError != null
                          ? MuatinColors.redBar
                          : MuatinColors.cardBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: _nameError != null
                          ? MuatinColors.redBar
                          : (isDark
                              ? MuatinColors.darkCardBorder
                              : MuatinColors.cardBorder),
                    ),
                  ),
                ),
              ),
              if (_nameError != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 14,
                      color: MuatinColors.redText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _nameError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: MuatinColors.redText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // Berat + Slider + Presets
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Berat',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    formatWeight(_unitWeightKg, useLbs: useLbs),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _unitWeightKg.clamp(0.1, 10.0),
                min: 0.1,
                max: 10.0,
                divisions: 99,
                activeColor: MuatinColors.mintPrimary,
                onChanged: (v) {
                  setState(() {
                    _unitWeightKg = double.parse(v.toStringAsFixed(2));
                  });
                },
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _weightPresets.map((p) {
                  final selected = (_unitWeightKg - p.kg).abs() < 0.01;
                  return GestureDetector(
                    onTap: () => setState(() => _unitWeightKg = p.kg),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? MuatinColors.greenBg
                            : (isDark ? MuatinColors.darkBgTop : Colors.white),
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
                        useLbs
                            ? formatWeight(
                                p.kg,
                                useLbs: true,
                                decimals: 1,
                              )
                            : p.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? MuatinColors.greenText : muted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Jumlah stepper
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jumlah',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      _MiniCircleBtn(
                        icon: Icons.remove,
                        onTap: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _MiniCircleBtn(
                        icon: Icons.add,
                        onTap: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Bag selector
              if (bags.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? MuatinColors.darkBgTop : Colors.white,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: isDark
                          ? MuatinColors.darkCardBorder
                          : MuatinColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: bags.map((b) {
                      final active = b.id == _selectedBag.id;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedBag = b),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: active
                                  ? MuatinColors.greenBg
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              '${b.typeLabel} ${formatWeight(b.limitKg, useLbs: useLbs, decimals: 0)}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color:
                                    active ? MuatinColors.greenText : muted,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Jenis barang
              const Text(
                'Jenis barang',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _ChoicePill(
                      label: 'Bawaan',
                      selected: !_isPlannedBuy,
                      onTap: () => setState(() => _isPlannedBuy = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ChoicePill(
                      label: 'Rencana beli',
                      selected: _isPlannedBuy,
                      onTap: () => setState(() => _isPlannedBuy = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Prioritas
              const Text(
                'Prioritas',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _ChoicePill(
                      label: 'Wajib',
                      selected: _priority == Item.priorityWajib,
                      onTap: () =>
                          setState(() => _priority = Item.priorityWajib),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _ChoicePill(
                      label: 'Penting',
                      selected: _priority == Item.priorityPenting,
                      onTap: () =>
                          setState(() => _priority = Item.priorityPenting),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: _ChoicePill(
                      label: 'Kalau ada sisa',
                      selected: _priority == Item.priorityKalauAdaSisa,
                      onTap: () => setState(
                        () => _priority = Item.priorityKalauAdaSisa,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Primary CTA
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MuatinColors.mintPrimary,
              foregroundColor: MuatinColors.forestDark,
              shape: const StadiumBorder(),
            ),
            onPressed: _isSaving ? null : () => _save(simulateOnly: false),
            child: Text(
              _isEdit ? 'Simpan perubahan' : 'Simpan ke tas',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_isEdit)
          Center(
            child: TextButton(
              onPressed: _deleteCurrent,
              child: const Text(
                'Hapus barang',
                style: TextStyle(
                  color: MuatinColors.redText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        else
          Center(
            child: TextButton(
              onPressed: () => _save(simulateOnly: true),
              child: const Text(
                'Simulasi saja',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );

    if (widget.embeddedInTab) return content;

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: content),
      ),
    );
  }
}

class _MiniCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _MiniCircleBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = icon == Icons.remove ? 'Kurangi jumlah' : 'Tambah jumlah';
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: isDark ? MuatinColors.darkBgTop : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color:
                isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 18)),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? MuatinColors.greenBg
              : (isDark ? MuatinColors.darkBgTop : Colors.white),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected
                ? MuatinColors.mintPrimary
                : (isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected
                  ? MuatinColors.greenText
                  : (isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted),
            ),
          ),
        ),
      ),
    );
  }
}
