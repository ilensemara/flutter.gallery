part of 'dependencies.dart';

// Instance GetIt untuk Dependency Injection (Service Locator)
final sl = GetIt.instance;

// Fungsi inisialisasi awal Supabase dan seluruh dependency fitur
initializeDependencies() async {
  // Hubungkan aplikasi ke proyek Supabase
  await Supabase.initialize(
    url: "https://hpmsrddntafvljsdxmye.supabase.co",
    publishableKey: "sb_publishable_Q3MmNDV4IV6QChRPMny4Gg_RI25BwH7",
  );

  // Daftarkan client Supabase sebagai singleton
  sl.registerLazySingleton(() => Supabase.instance.client);

  // Daftarkan dependency fitur Todo
  _todo();
}

// Registrasi Data Source, Repository, Use Case, dan BLoC untuk fitur Todo
_todo() {
  sl
    // Data sources
    ..registerLazySingleton<TodoRemoteDataSource>(
        () => TodoRemoteDataSourceImpl(supabaseClient: sl()))
    // Repositories
    ..registerLazySingleton<TodoRepository>(
        () => TodoRepositoryImpl(remoteDataSource: sl()))
    // Use cases
    ..registerLazySingleton(() => AddTodoUseCase(repository: sl()))
    ..registerLazySingleton(() => DeleteTodoUseCase(repository: sl()))
    ..registerLazySingleton(() => GetTodosUseCase(repository: sl()))
    ..registerLazySingleton(() => UpdateTodoUseCase(repository: sl()))
    // Blocs
    ..registerFactory(
      () => TodoBloc(
        addTodoUseCase: sl(),
        getTodosUseCase: sl(),
        updateTodoUseCase: sl(),
        deleteTodoUseCase: sl(),
      ),
    );
}
