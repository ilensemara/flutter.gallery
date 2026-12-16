import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/eco_store.dart';
import 'pages/intro_slides_page.dart';
import 'pages/main_shell_page.dart';
import 'services/api_service.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cek apakah sudah ada token login yang tersimpan di SharedPreferences
  final savedSession = await EcoApiService.getSavedSession();
  if (savedSession != null) {
    EcoStore.instance.setSession(savedSession);
  }

  runApp(EcoPointApp(isLoggedIn: savedSession != null));
}

class EcoPointApp extends StatelessWidget {
  final bool isLoggedIn;
  const EcoPointApp({super.key, this.isLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoPoin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryGreen),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: isLoggedIn ? const MainShellPage() : const IntroSlidesPage(),
    );
  }
}
