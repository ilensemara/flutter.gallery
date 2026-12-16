import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Qr Code untuk POV Nasabah & Pembeli sesuai desain Figma
class QrCodePage extends StatelessWidget {
  const QrCodePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final session = store.session;
        final isPembeli = store.activeRole == UserRole.pembeli;

        final nama = isPembeli
            ? (session?.fullName ?? 'Hartono')
            : (session?.fullName ?? 'Mariana S.');
        final avatarAsset = isPembeli
            ? 'assets/images/avatar_hartono.png'
            : 'assets/images/avatar_mariana.png';
        final roleCaption = isPembeli ? 'Kode Pembeli' : 'Kode Nasabah';
        final instruction = isPembeli
            ? 'Scan QR untuk verifikasi pesanan'
            : 'Scan untuk setor sampah';
        final qrPayload =
            'ECOPOIN-${store.activeRole.label.toUpperCase()}-${session?.username ?? nama.toUpperCase()}';

        final qrApiUrl =
            '${EcoApiService.buildQrCodeUrl(qrPayload, size: 240)}&color=09703E&bgcolor=FFFFFF';

        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            child: Column(
              children: [
                // Header putih "Qr Code" sesuai Figma
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: const Row(
                    children: [
                      EcoBackButton(),
                      SizedBox(width: 24),
                      Text(
                        'Qr Code',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),

                // Kartu putih QR Code di tengah latar hijau sesuai Figma
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 24,
                      ),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 340),
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Baris avatar + nama user
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                EcoAvatar(
                                  localAsset: avatarAsset,
                                  networkUrl: session?.imageUrl,
                                  size: 52,
                                  borderRadius: 26,
                                ),
                                const SizedBox(width: 14),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        roleCaption,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGray
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        nama,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDeep,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            Text(
                              instruction,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textGray,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // QR Code hijau tua (#09703E) via API + fallback ikon tajam
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color:
                                      AppColors.deepGreen.withValues(alpha: 0.2),
                                  width: 1.5,
                                ),
                              ),
                              child: Image.network(
                                qrApiUrl,
                                width: 210,
                                height: 210,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const SizedBox(
                                    width: 210,
                                    height: 210,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 200,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Mitra: ${store.mitraAktif}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
