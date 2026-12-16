import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:todo_tutorial/core/exceptions/server_exception.dart';
import 'package:todo_tutorial/features/todo/data/models/todo_model.dart';

import 'todo_remote_data_source.dart';

// Implementasi sumber data jarak jauh (Supabase) untuk operasi CRUD tabel 'todos'
class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final SupabaseClient _supabaseClient;

  TodoRemoteDataSourceImpl({
    required SupabaseClient supabaseClient,
  }) : _supabaseClient = supabaseClient;

  // Tambah data todo baru ke tabel 'todos' di Supabase
  @override
  Future<void> addTodo({
    required String title,
  }) async {
    return run(() {
      return _supabaseClient.from('todos').insert({
        'title': title,
      });
    });
  }

  // Hapus data todo berdasarkan id
  @override
  Future<void> deleteTodo({
    required int id,
  }) async {
    return run(() {
      return _supabaseClient.from('todos').delete().eq('id', id);
    });
  }

  // Ambil semua data todo (diurutkan yang belum selesai dulu, lalu abjad)
  @override
  Future<List<TodoModel>> getTodos() async {
    return run(() async {
      final response = await _supabaseClient
          .from('todos')
          .select()
          .order('is_checked', ascending: true)
          .order('title', ascending: true);

      return TodoModel.fromJsonList(response);
    });
  }

  // Perbarui judul atau status is_checked pada todo tertentu
  @override
  Future<void> updateTodo({required int id, String? title, bool? isChecked}) {
    return run(() {
      final data = <String, dynamic>{};
      if (title != null) {
        data['title'] = title;
      }
      if (isChecked != null) {
        data['is_checked'] = isChecked;
      }

      return _supabaseClient.from('todos').update(data).eq('id', id);
    });
  }

  Future<T> run<T>(Future<T> Function() function) async {
    try {
      return await function();
    } on PostgrestException catch (error) {
      throw ServerException(message: error.message);
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }
}
