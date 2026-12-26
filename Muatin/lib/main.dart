import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/trip_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/muatin_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init: $e');
  }
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const MuatinApp());
}

class MuatinApp extends StatelessWidget {
  const MuatinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadSession()),
        ChangeNotifierProvider(create: (_) => TripProvider()..loadTrips()),
      ],
      child: Consumer<TripProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Muatin',
            debugShowCheckedModeBanner: false,
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: MuatinTheme.light(),
            darkTheme: MuatinTheme.dark(),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
