// Entity (model domain) yang merepresentasikan satu item Todo
class Todo {
  final int id;
  final String title;
  final bool isChecked;

  Todo({
    required this.id,
    required this.title,
    required this.isChecked,
  });
}
