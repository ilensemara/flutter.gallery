import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'intro_slides_page.dart';
import 'login_page.dart';
import 'register_page.dart';

/// Halaman Onboarding / Welcome sesuai Figma node 1:118
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  // Logo vertikal EcoPoin dari Figma
                  Image.asset(
                    'assets/images/logo_vertical.png',
                    height: 270,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 48),

                  // Tombol Login (Primary Green #2D763D)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Tombol Register (Outlined #2D763D)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterPage(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryGreen,
                        side: const BorderSide(
                          color: AppColors.primaryGreen,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Or Login with (Facebook, Google, Apple)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: EcoSocialLoginRow(
                      dividerText: 'Or Login with',
                      onSocialTap: (provider) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Silakan gunakan Login API DummyJSON melalui tombol Login (akun contoh: emilys / emilyspass).',
                            ),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Link lihat panduan onboarding
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const IntroSlidesPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Lihat Pengenalan EcoPoin',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textGray,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
