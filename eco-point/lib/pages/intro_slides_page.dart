import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'welcome_page.dart';

class IntroSlidesPage extends StatefulWidget {
  const IntroSlidesPage({super.key});

  @override
  State<IntroSlidesPage> createState() => _IntroSlidesPageState();
}

class _IntroSlidesPageState extends State<IntroSlidesPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToWelcome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingMint,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                // Header: Back / Skip + Logo EcoPoin
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      EcoBackButton(
                        onTap: () {
                          if (_currentPage > 0) {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          } else {
                            _goToWelcome();
                          }
                        },
                      ),
                      TextButton(
                        onPressed: _goToWelcome,
                        child: const Text(
                          'Lewati',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Logo horizontal EcoPoin sesuai Figma
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Image.asset(
                    'assets/images/logo_horizontal.png',
                    height: 56,
                    fit: BoxFit.contain,
                  ),
                ),

                // 3 Slide Onboarding sesuai node Figma 1:245, 1:278, 1:431
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    children: [
                      _buildSlide(
                        illustration: Image.asset(
                          'assets/images/onboarding_trash.png',
                          width: 240,
                          height: 185,
                          fit: BoxFit.contain,
                        ),
                        title: 'Menabung Dengan Sampah',
                        subtitle:
                            'Mengumpulkan sampah, tanpa terasa saldo bertambah.',
                      ),
                      _buildSlide(
                        illustration: SvgPicture.asset(
                          'assets/images/onboarding_plant.svg',
                          width: 150,
                          height: 195,
                          fit: BoxFit.contain,
                        ),
                        title: 'Isi ulang kebutuhan\nrumah tangga',
                        subtitle:
                            'Mengumpulkan sampah, bisa mengisi ulang sabun yang habis dirumah',
                      ),
                      _buildSlide(
                        illustration: SvgPicture.asset(
                          'assets/images/onboarding_globe.svg',
                          width: 120,
                          height: 145,
                          fit: BoxFit.contain,
                        ),
                        title: 'Lingkungan bersih',
                        subtitle: 'Lingkungan sekitar menjadi bersih dan sehat',
                        showMasukButton: true,
                      ),
                    ],
                  ),
                ),

                // Indikator titik (3 dots) di bagian bawah sesuai Figma
                Padding(
                  padding: const EdgeInsets.only(bottom: 36, top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final bool active = _currentPage == index;
                      return GestureDetector(
                        onTap: () => _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active
                                ? AppColors.buttonDarkGreen
                                : Colors.transparent,
                            border: Border.all(
                              color: AppColors.buttonDarkGreen,
                              width: 1.5,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlide({
    required Widget illustration,
    required String title,
    required String subtitle,
    bool showMasukButton = false,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            illustration,
            const SizedBox(height: 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Colors.black,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w300,
                color: Colors.black87,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 32),
            if (showMasukButton)
              SizedBox(
                width: 112,
                height: 52,
                child: ElevatedButton(
                  onPressed: _goToWelcome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonDarkGreen,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Masuk',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else
              TextButton.icon(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.buttonDarkGreen,
                  size: 18,
                ),
                label: const Text(
                  'Lanjut',
                  style: TextStyle(
                    color: AppColors.buttonDarkGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
