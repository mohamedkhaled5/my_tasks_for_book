import 'package:flutter_test/flutter_test.dart';
import 'package:my_tasks/data/task_repository.dart';
import 'package:my_tasks/models/task.dart';
import 'package:my_tasks/state/task_store.dart';

void main() {
  late TaskStore store;
  late InMemoryTaskRepository repository;

  setUp(() {
    repository = InMemoryTaskRepository();
    store = TaskStore(repository: repository);
  });

  test('starts empty', () {
    expect(store.tasks, isEmpty);
    expect(store.totalCount, 0);
  });

  test('add puts the newest task first and counts it', () {
    store.add(title: 'first');
    store.add(title: 'second');

    expect(store.tasks.first.title, 'second');
    expect(store.totalCount, 2);
    expect(store.openCount, 2);
    expect(store.doneCount, 0);
  });

  test('add trims the title and keeps the priority and date', () {
    final task = store.add(
      title: '  pay the bill  ',
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 12, 31),
    );

    expect(task.title, 'pay the bill');
    expect(task.priority, TaskPriority.high);
    expect(task.dueDate, DateTime(2026, 12, 31));
  });

  test('toggle flips done and moves the counters', () {
    final task = store.add(title: 'write notes');

    store.toggle(task.id);

    expect(store.byId(task.id)!.done, isTrue);
    expect(store.doneCount, 1);
    expect(store.openCount, 0);
  });

  test('toggle on a missing id does nothing', () {
    store.add(title: 'only one');
    store.toggle('nope');

    expect(store.doneCount, 0);
    expect(store.totalCount, 1);
  });

  test('remove deletes the task', () {
    final task = store.add(title: 'temporary');

    store.remove(task.id);

    expect(store.byId(task.id), isNull);
    expect(store.tasks, isEmpty);
  });

  test('the filter narrows the visible list without changing the total', () {
    final a = store.add(title: 'open one');
    store.add(title: 'open two');
    store.toggle(a.id);

    store.setFilter(TaskFilter.done);
    expect(store.visibleTasks.single.id, a.id);
    expect(store.totalCount, 2);

    store.setFilter(TaskFilter.open);
    expect(store.visibleTasks.length, 1);
    expect(store.visibleTasks.single.id, isNot(a.id));

    store.setFilter(TaskFilter.all);
    expect(store.visibleTasks.length, 2);
  });

  test('every change is saved to the repository', () async {
    store.add(title: 'saved');
    await Future<void>.delayed(Duration.zero);

    final saved = await repository.load();
    expect(saved.single.title, 'saved');
  });

  test('load reads what the repository holds', () async {
    await repository.save([const Task(id: 'x', title: 'from disk')]);

    await store.load();

    expect(store.tasks.single.title, 'from disk');
  });

  test('notifies listeners on add and on filter change', () {
    var notifications = 0;
    store.addListener(() => notifications++);

    store.add(title: 'a task');
    store.setFilter(TaskFilter.open);

    expect(notifications, greaterThanOrEqualTo(2));
  });

  test('the theme toggles between dark and light', () {
    final before = store.themeMode;
    store.toggleTheme();
    final afterFirst = store.themeMode;

    expect(afterFirst, isNot(before));
    store.toggleTheme();
    expect(store.themeMode, isNot(afterFirst));
  });
}
