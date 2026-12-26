import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';
import 'add_item_screen.dart';
import 'home_screen.dart';
import 'trips_screen.dart';
import 'weather_screen.dart';

/// Kerangka utama aplikasi dengan 4 tab Bottom Navigation:
/// Beranda, Perjalanan, Tambah, dan Cuaca.
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final activeTrip = provider.activeTrip;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget currentBody;
    switch (_currentIndex) {
      case 0:
        currentBody = HomeScreen(onNavigateTab: _switchTab);
        break;
      case 1:
        currentBody = const TripsScreen();
        break;
      case 2:
        final bags = activeTrip?.id != null
            ? provider.bagsForTrip(activeTrip!.id!)
            : const [];
        if (activeTrip == null || bags.isEmpty) {
          currentBody = _NoTripTabPlaceholder(
            screenTitle: 'Cek berat barang',
            title: 'Belum ada koper aktif',
            subtitle:
                'Buat perjalanan dulu agar bisa mengecek atau menambah berat barang.',
            onAction: () => _switchTab(1),
            actionLabel: 'Buka Perjalanan',
          );
        } else {
          currentBody = AddItemScreen(
            bag: bags.first,
            embeddedInTab: true,
          );
        }
        break;
      case 3:
      default:
        if (activeTrip == null) {
          currentBody = _NoTripTabPlaceholder(
            screenTitle: 'Cuaca dan saran bawaan',
            title: 'Belum ada perjalanan aktif',
            subtitle:
                'Buat perjalanan dengan kota tujuan untuk melihat prakiraan cuaca dan saran bawaan.',
            onAction: () => _switchTab(1),
            actionLabel: 'Buka Perjalanan',
          );
        } else {
          currentBody = WeatherScreen(
            trip: activeTrip,
            embeddedInTab: true,
          );
        }
        break;
    }

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.02),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: currentBody,
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark ? MuatinColors.darkCardBg : MuatinColors.cardBg,
            border: Border(
              top: BorderSide(
                color: isDark
                    ? MuatinColors.darkCardBorder
                    : MuatinColors.cardBorder,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Beranda',
                    selected: _currentIndex == 0,
                    onTap: () => _switchTab(0),
                  ),
                  _NavItem(
                    icon: Icons.luggage_outlined,
                    activeIcon: Icons.luggage_rounded,
                    label: 'Perjalanan',
                    selected: _currentIndex == 1,
                    onTap: () => _switchTab(1),
                  ),
                  _NavItem(
                    icon: Icons.add_circle_outline_rounded,
                    activeIcon: Icons.add_circle_rounded,
                    label: 'Tambah',
                    selected: _currentIndex == 2,
                    onTap: () => _switchTab(2),
                  ),
                  _NavItem(
                    icon: Icons.wb_sunny_outlined,
                    activeIcon: Icons.wb_sunny_rounded,
                    label: 'Cuaca',
                    selected: _currentIndex == 3,
                    onTap: () => _switchTab(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeFg = isDark ? MuatinColors.mintPrimary : MuatinColors.greenText;
    final inactiveFg = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? MuatinColors.greenBg.withValues(alpha: isDark ? 0.18 : 1.0)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: selected ? activeFg : inactiveFg,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeFg : inactiveFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoTripTabPlaceholder extends StatelessWidget {
  final String screenTitle;
  final String title;
  final String subtitle;
  final VoidCallback onAction;
  final String actionLabel;

  const _NoTripTabPlaceholder({
    required this.screenTitle,
    required this.title,
    required this.subtitle,
    required this.onAction,
    required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            screenTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          Expanded(
            child: Center(
              child: MuatinCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.luggage_outlined,
                      size: 56,
                      color: MuatinColors.mintPrimary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(subtitle, textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: MuatinColors.mintPrimary,
                        foregroundColor: MuatinColors.forestDark,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                      ),
                      onPressed: onAction,
                      child: Text(
                        actionLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
