import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_tutorial/core/dependencies/dependencies.dart';
import 'package:todo_tutorial/features/todo/presentation/blocs/todo_bloc.dart';
import 'package:todo_tutorial/features/todo/presentation/pages/todo_page.dart';

// Titik masuk utama aplikasi Flutter
void main() async {
  // Pastikan binding Flutter siap sebelum menjalankan proses async
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Supabase & Dependency Injection (GetIt)
  await initializeDependencies();

  // Daftarkan BLoC ke root aplikasi agar bisa diakses di seluruh halaman
  runApp(MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<TodoBloc>(),
      ),
    ],
    child: const MainApp(),
  ));
}

// Widget utama aplikasi
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoPage(),
    );
  }
}
