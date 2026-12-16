import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'setor_sampah_page.dart';

/// Halaman Scan Barcode sesuai desain Figma node 1:1519
/// Juga memanfaatkan QR Code API (https://api.qrserver.com/v1/create-qr-code/)
class ScanBarcodePage extends StatefulWidget {
  const ScanBarcodePage({super.key});

  @override
  State<ScanBarcodePage> createState() => _ScanBarcodePageState();
}

class _ScanBarcodePageState extends State<ScanBarcodePage> {
  int _selectedNasabahIndex = 1; // Default Mariana sesuai screenshot Figma
  bool _showLiveQr = false;

  @override
  Widget build(BuildContext context) {
    final nasabahList = EcoStore.instance.nasabahLokal;
    final NasabahModel detected = nasabahList[_selectedNasabahIndex];
    final String qrApiUrl = EcoApiService.buildQrCodeUrl(
      'ECOPOIN-NASABAH-${detected.id}-${detected.nama.toUpperCase()}',
      size: 200,
    );

    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: SafeArea(
        child: Column(
          children: [
            // Header putih sesuai Figma
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  const EcoBackButton(),
                  const SizedBox(width: 24),
                  const Expanded(
                    child: Text(
                      'Scan Barcode',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _showLiveQr = !_showLiveQr),
                    icon: Icon(
                      _showLiveQr ? Icons.camera_alt_outlined : Icons.qr_code_2,
                      size: 18,
                      color: AppColors.deepGreen,
                    ),
                    label: Text(
                      _showLiveQr ? 'Kamera' : 'QR API',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Area Scanner dengan background foto dari Figma + overlay kartu nasabah
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background scan_bg.png dari Figma
                  Image.asset(
                    'assets/images/scan_bg.png',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: AppColors.deepGreen.withValues(alpha: 0.22),
                  ),

                  // Frame scanner di tengah (bisa tampilkan QR API langsung)
                  Align(
                    alignment: const Alignment(0, -0.35),
                    child: GestureDetector(
                      onTap: () {
                        // Simulasi memindai nasabah berikutnya saat area QR ditekan
                        setState(() {
                          _selectedNasabahIndex =
                              (_selectedNasabahIndex + 1) % nasabahList.length;
                        });
                      },
                      child: Container(
                        width: 220,
                        height: 220,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _showLiveQr
                              ? AppColors.white.withValues(alpha: 0.95)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.white,
                            width: 2.5,
                          ),
                        ),
                        child: _showLiveQr
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.network(
                                    qrApiUrl,
                                    width: 155,
                                    height: 155,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.qr_code_2,
                                      size: 120,
                                      color: AppColors.deepGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'QR ${detected.nama} (Tap ganti)',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepGreen,
                                    ),
                                  ),
                                ],
                              )
                            : const Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    'Ketuk bingkai untuk ganti nasabah',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 6,
                                          color: Colors.black54,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),

                  // Kartu Putih Bawah: Hasil Scan Nasabah + Tombol SETOR
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Box info nasabah terdeteksi
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.deepGreen,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                EcoAvatar(
                                  localAsset: detected.localAvatar,
                                  networkUrl: detected.networkAvatar,
                                  size: 52,
                                  borderRadius: 14,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        detected.nama,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        detected.phone,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textHint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Ganti Nasabah',
                                  onPressed: () {
                                    setState(() {
                                      _selectedNasabahIndex =
                                          (_selectedNasabahIndex + 1) %
                                              nasabahList.length;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.swap_horiz_rounded,
                                    color: AppColors.deepGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Tombol SETOR (#09703E) sesuai Figma
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        SetorSampahPage(nasabah: detected),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.deepGreen,
                                foregroundColor: AppColors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: const Text(
                                'SETOR',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
