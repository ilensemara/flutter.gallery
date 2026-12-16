part of 'todo_bloc.dart';

// Daftar event (aksi) yang dapat dikirim ke TodoBloc
@immutable
sealed class TodoEvent {}

final class AddTodoEvent extends TodoEvent {
  final String title;

  AddTodoEvent({required this.title});
}

final class GetTodosEvent extends TodoEvent {}

final class UpdateTodoEvent extends TodoEvent {
  final int id;
  final String? title;
  final bool? isChecked;

  UpdateTodoEvent({
    required this.id,
    this.title,
    this.isChecked,
  });
}

final class DeleteTodoEvent extends TodoEvent {
  final int id;

  DeleteTodoEvent({required this.id});
}
