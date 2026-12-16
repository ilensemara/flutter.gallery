import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_tutorial/features/todo/domain/entities/todo.dart';
import 'package:todo_tutorial/features/todo/presentation/blocs/todo_bloc.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  static const String routeName = '/todo';

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Ambil daftar todo dari Supabase saat halaman pertama kali dibuka
    context.read<TodoBloc>().add(GetTodosEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // Bagian Header / AppBar (judul Todo dibuat di tengah)
        appBar: AppBar(
          title: const Text('Todo'),
          centerTitle: true,
        ),
        // Tombol tambah todo (Floating Action Button)
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _addTodo(context);
          },
          child: const Icon(Icons.add),
        ),
        // Bagian Body: mendengarkan perubahan state dari TodoBloc
        body: BlocBuilder<TodoBloc, TodoState>(
          builder: (context, state) {
            // Tampilan loading saat data sedang diambil
            if (state is InitialState || state is LoadingState) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Tampilan pesan error jika gagal mengambil data
            if (state is FailureState) {
              return Center(
                child: Text(state.message),
              );
            }

            // Tampilan daftar todo jika data berhasil dimuat
            return ListView.builder(
              itemCount: (state as SuccessState<List<Todo>>).data.length,
              itemBuilder: (context, index) {
                final todo = state.data[index];

                return ListTile(
                  // Judul todo (dicoret jika sudah selesai / isChecked == true)
                  title: Text(
                    todo.title,
                    style: TextStyle(
                      decoration: todo.isChecked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  // Ikon centang status selesai
                  leading: Icon(
                    todo.isChecked
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                  ),
                  // Tombol aksi edit dan hapus di sisi kanan
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _updateTodoTitle(context, todo);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          context
                              .read<TodoBloc>()
                              .add(DeleteTodoEvent(id: todo.id));
                        },
                      ),
                    ],
                  ),
                  // Ketuk item untuk mengubah status centang (selesai / belum)
                  onTap: () {
                    context.read<TodoBloc>().add(
                          UpdateTodoEvent(
                            id: todo.id,
                            isChecked: !todo.isChecked,
                          ),
                        );
                  },
                );
              },
            );
          },
        ));
  }

  // Dialog untuk menambahkan todo baru
  void _addTodo(BuildContext context) {
    _controller.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Todo'),
          content: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Enter todo title',
            ),
            focusNode: FocusNode()..requestFocus(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<TodoBloc>()
                    .add(AddTodoEvent(title: _controller.text));
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // Dialog untuk mengedit judul todo yang sudah ada
  void _updateTodoTitle(BuildContext context, Todo todo) {
    _controller.text = todo.title;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Todo'),
          content: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Enter todo title',
            ),
            focusNode: FocusNode()..requestFocus(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<TodoBloc>().add(
                      UpdateTodoEvent(
                        id: todo.id,
                        title: _controller.text,
                      ),
                    );
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
