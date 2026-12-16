import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../widgets/eco_widgets.dart';
import 'home_nasabah_page.dart';
import 'home_page.dart';
import 'home_pembeli_page.dart';
import 'keuangan_page.dart';
import 'nasabah_page.dart';
import 'profile_page.dart';
import 'qr_code_page.dart';
import 'scan_barcode_page.dart';
import 'transaksi_page.dart';

/// Wadah utama aplikasi untuk 3 POV (Menu Mitra, Menu Nasabah, Menu Pembeli)
/// dengan Floating Bottom Navigation sesuai desain Figma
class MainShellPage extends StatefulWidget {
  final int initialIndex;
  const MainShellPage({super.key, this.initialIndex = 0});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _openCenterAction(UserRole role) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => role == UserRole.mitra
            ? const ScanBarcodePage()
            : const QrCodePage(),
      ),
    );
  }

  Widget _buildHomeForRole(UserRole role) {
    switch (role) {
      case UserRole.mitra:
        return HomePage(onNavigateTab: _switchTab);
      case UserRole.nasabah:
        return HomeNasabahPage(onNavigateTab: _switchTab);
      case UserRole.pembeli:
        return const HomePembeliPage();
    }
  }

  Widget _buildThirdTabForRole(UserRole role) {
    if (role == UserRole.mitra) {
      return NasabahPage(onBackToHome: () => _switchTab(0));
    }
    return KeuanganPage(onBackToHome: () => _switchTab(0));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final role = EcoStore.instance.activeRole;
        final pages = [
          _buildHomeForRole(role),
          TransaksiPage(onBackToHome: () => _switchTab(0)),
          _buildThirdTabForRole(role),
          const ProfilePage(),
        ];

        return Scaffold(
          extendBody: true,
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: EcoFloatingBottomNav(
            currentIndex: _currentIndex,
            role: role,
            onSelectTab: _switchTab,
            onScanTap: () => _openCenterAction(role),
          ),
        );
      },
    );
  }
}
