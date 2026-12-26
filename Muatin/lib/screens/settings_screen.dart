import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';

/// 16 Pengaturan sesuai desain Figma Muatin.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _confirmClearVisible = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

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
                      'Pengaturan',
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
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    // Satuan
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Satuan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Satuan berat utama',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? MuatinColors.darkBgTop
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color: isDark
                                    ? MuatinColors.darkCardBorder
                                    : MuatinColors.cardBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                _UnitOption(
                                  label: 'kg',
                                  selected: !provider.useLbs,
                                  onTap: () => provider.setUseLbs(false),
                                ),
                                _UnitOption(
                                  label: 'lb',
                                  selected: provider.useLbs,
                                  onTap: () => provider.setUseLbs(true),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Batas bawaan
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Batas bawaan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _LimitStepper(
                            label: 'Bagasi',
                            valueText: formatWeight(
                              provider.defaultBagasiLimit,
                              useLbs: provider.useLbs,
                              decimals: 0,
                            ),
                            onMinus: () => provider.setDefaultBagasiLimit(
                              provider.defaultBagasiLimit - 1,
                            ),
                            onPlus: () => provider.setDefaultBagasiLimit(
                              provider.defaultBagasiLimit + 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _LimitStepper(
                            label: 'Kabin',
                            valueText: formatWeight(
                              provider.defaultKabinLimit,
                              useLbs: provider.useLbs,
                              decimals: 0,
                            ),
                            onMinus: () => provider.setDefaultKabinLimit(
                              provider.defaultKabinLimit - 1,
                            ),
                            onPlus: () => provider.setDefaultKabinLimit(
                              provider.defaultKabinLimit + 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Tampilan
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tampilan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Mode gelap',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: provider.isDarkMode,
                            activeTrackColor: MuatinColors.mintPrimary,
                            onChanged: provider.setDarkMode,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Data
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Data',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(
                              () => _confirmClearVisible = !_confirmClearVisible,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              child: Text(
                                'Hapus semua data',
                                style: TextStyle(
                                  color: MuatinColors.adaptiveRedText(context),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          if (_confirmClearVisible) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MuatinColors.redText.withValues(
                                        alpha: 0.25,
                                      )
                                    : MuatinColors.redBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Yakin hapus semua perjalanan dan daftar barang? Tindakan ini tidak dapat dibatalkan.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: MuatinColors.adaptiveRedText(
                                        context,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor:
                                              MuatinColors.forestDark,
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: () => setState(
                                          () => _confirmClearVisible = false,
                                        ),
                                        child: const Text('Batal'),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: MuatinColors.redText,
                                          foregroundColor: Colors.white,
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: () async {
                                          final messenger =
                                              ScaffoldMessenger.of(context);
                                          await provider.clearAllData();
                                          if (mounted) {
                                            setState(
                                              () => _confirmClearVisible = false,
                                            );
                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Semua data telah dihapus.',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        child: const Text('Ya, hapus'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Tentang Muatin
                    MuatinCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tentang Muatin',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Versi 1.0.0',
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ],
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

class _UnitOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnitOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? MuatinColors.greenBg : Colors.transparent,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? MuatinColors.greenText : MuatinColors.sageMuted,
          ),
        ),
      ),
    );
  }
}

class _LimitStepper extends StatelessWidget {
  final String label;
  final String valueText;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _LimitStepper({
    required this.label,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        Semantics(
          button: true,
          label: 'Kurangi batas $label',
          child: Material(
            color: isDark ? MuatinColors.darkBgTop : Colors.white,
            shape: CircleBorder(
              side: BorderSide(
                color: isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder,
              ),
            ),
            child: InkWell(
              onTap: onMinus,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.remove, size: 16),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            valueText,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        Semantics(
          button: true,
          label: 'Tambah batas $label',
          child: Material(
            color: isDark ? MuatinColors.darkBgTop : Colors.white,
            shape: CircleBorder(
              side: BorderSide(
                color: isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder,
              ),
            ),
            child: InkWell(
              onTap: onPlus,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.add, size: 16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
