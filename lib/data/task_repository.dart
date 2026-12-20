import '../models/task.dart';

/// Where tasks live. The app talks to this interface, so a real backend can be
/// swapped in later without touching the screens.
abstract class TaskRepository {
  Future<List<Task>> load();
  Future<void> save(List<Task> tasks);
}

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository([List<Task>? seed]) : _tasks = [...?seed];

  List<Task> _tasks;

  @override
  Future<List<Task>> load() async => List.unmodifiable(_tasks);

  @override
  Future<void> save(List<Task> tasks) async {
    _tasks = [...tasks];
  }
}
