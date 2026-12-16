import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_tutorial/features/todo/domain/use_cases/add_todo_use_case.dart';
import 'package:todo_tutorial/features/todo/domain/use_cases/delete_todo_use_case.dart';
import 'package:todo_tutorial/features/todo/domain/use_cases/get_todos_use_case.dart';
import 'package:todo_tutorial/features/todo/domain/use_cases/update_todo_use_case.dart';

part 'todo_state.dart';
part 'todo_event.dart';

// BLoC pengelola state dan logika event untuk fitur Todo
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final AddTodoUseCase _addTodoUseCase;
  final GetTodosUseCase _getTodosUseCase;
  final UpdateTodoUseCase _updateTodoUseCase;
  final DeleteTodoUseCase _deleteTodoUseCase;

  TodoBloc({
    required AddTodoUseCase addTodoUseCase,
    required GetTodosUseCase getTodosUseCase,
    required UpdateTodoUseCase updateTodoUseCase,
    required DeleteTodoUseCase deleteTodoUseCase,
  })  : _addTodoUseCase = addTodoUseCase,
        _getTodosUseCase = getTodosUseCase,
        _updateTodoUseCase = updateTodoUseCase,
        _deleteTodoUseCase = deleteTodoUseCase,
        super(InitialState()) {
    on<AddTodoEvent>(_onAddTodo);
    on<GetTodosEvent>(_onGetTodos);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
  }

  // Tambah todo baru, lalu muat ulang daftar todo
  FutureOr<void> _onAddTodo(
    AddTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _addTodoUseCase(title: event.title);
    result.fold(
      (error) => emit(FailureState(error.message)),
      (data) => add(GetTodosEvent()),
    );
  }

  // Ambil seluruh daftar todo dari repository
  FutureOr<void> _onGetTodos(
    GetTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _getTodosUseCase();
    result.fold(
      (error) => emit(FailureState(error.message)),
      (data) => emit(SuccessState(data)),
    );
  }

  // Perbarui judul atau status centang todo, lalu muat ulang daftar
  FutureOr<void> _onUpdateTodo(
    UpdateTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _updateTodoUseCase(
      id: event.id,
      title: event.title,
      isChecked: event.isChecked,
    );
    result.fold(
      (error) => emit(FailureState(error.message)),
      (data) => add(GetTodosEvent()),
    );
  }

  // Hapus todo berdasarkan ID, lalu muat ulang daftar
  FutureOr<void> _onDeleteTodo(
    DeleteTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _deleteTodoUseCase(id: event.id);
    result.fold(
      (error) => emit(FailureState(error.message)),
      (data) => add(GetTodosEvent()),
    );
  }
}
