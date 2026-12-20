import 'package:material_ui/material_ui.dart';

import '../data/task_repository.dart';
import '../models/task.dart';

enum TaskFilter { all, open, done }

class TaskStore extends ChangeNotifier {
  TaskStore({required this.repository});

  final TaskRepository repository;

  final List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  ThemeMode _themeMode = ThemeMode.system;
  int _counter = 0;

  List<Task> get tasks => List.unmodifiable(_tasks);
  TaskFilter get filter => _filter;
  ThemeMode get themeMode => _themeMode;

  List<Task> get visibleTasks => switch (_filter) {
    TaskFilter.all => tasks,
    TaskFilter.open => _tasks.where((t) => !t.done).toList(),
    TaskFilter.done => _tasks.where((t) => t.done).toList(),
  };

  int get totalCount => _tasks.length;
  int get doneCount => _tasks.where((t) => t.done).length;
  int get openCount => totalCount - doneCount;

  Future<void> load() async {
    final loaded = await repository.load();
    _tasks
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  Task add({
    required String title,
    String notes = '',
    TaskPriority priority = TaskPriority.normal,
    DateTime? dueDate,
  }) {
    _counter += 1;
    final task = Task(
      id: 't$_counter',
      title: title.trim(),
      notes: notes.trim(),
      priority: priority,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    _persist();
    return task;
  }

  void toggle(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(done: !_tasks[index].done);
    _persist();
  }

  void remove(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _persist();
  }

  Task? byId(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  void _persist() {
    repository.save(_tasks);
    notifyListeners();
  }
}
