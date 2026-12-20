import 'package:flutter_test/flutter_test.dart';
import 'package:my_tasks/models/task.dart';

void main() {
  group('Task', () {
    test('copyWith keeps the id and changes only what it is given', () {
      final task = Task(id: 't1', title: 'review 214');
      final done = task.copyWith(done: true);

      expect(done.id, 't1');
      expect(done.title, 'review 214');
      expect(done.done, isTrue);
      expect(task.done, isFalse, reason: 'the original stays unchanged');
    });

    test('survives a json round trip', () {
      final task = Task(
        id: 't2',
        title: 'call the bank',
        notes: 'before noon',
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 12, 31),
      );

      final restored = Task.fromJson(task.toJson());

      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.notes, task.notes);
      expect(restored.priority, TaskPriority.high);
      expect(restored.dueDate, DateTime(2026, 12, 31));
    });

    test('an unknown priority falls back to normal instead of throwing', () {
      final restored = Task.fromJson({
        'id': 't3',
        'title': 'old record',
        'priority': 'urgent',
      });

      expect(restored.priority, TaskPriority.normal);
      expect(restored.done, isFalse);
    });

    test('is overdue only after the due day has ended and only when open', () {
      final task = Task(
        id: 't4',
        title: 'pay the bill',
        dueDate: DateTime(2026, 12, 20),
      );
      final sameDayLate = DateTime(2026, 12, 20, 23, 59);
      final nextDay = DateTime(2026, 12, 21, 0, 1);

      expect(task.isOverdue(sameDayLate), isFalse);
      expect(task.isOverdue(nextDay), isTrue);
      expect(task.copyWith(done: true).isOverdue(nextDay), isFalse);
      expect(
        const Task(id: 't5', title: 'no date').isOverdue(nextDay),
        isFalse,
      );
    });
  });
}
