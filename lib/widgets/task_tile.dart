import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/task_validation.dart';

/// One row in the list. It animates its own colour and strike-through, so
/// completing a task reads as a change, not a jump.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onOpen,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue(DateTime.now());
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onOpen,
        leading: IconButton(
          onPressed: onToggle,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              task.done ? Icons.check_circle : Icons.radio_button_unchecked,
              key: ValueKey(task.done),
              color: task.done
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
          ),
          tooltip: task.done ? 'إعادة إلى غير المنجزة' : 'وسم كمنجزة',
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: theme.textTheme.titleMedium!.copyWith(
            decoration: task.done ? TextDecoration.lineThrough : null,
            color: task.done
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
          child: Text(task.title),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            _subtitle(overdue),
            style: theme.textTheme.bodySmall!.copyWith(
              color: overdue
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: Icon(
          task.priority == TaskPriority.high
              ? Icons.priority_high
              : task.priority == TaskPriority.low
              ? Icons.low_priority
              : Icons.drag_handle,
          color: task.priority == TaskPriority.high
              ? theme.colorScheme.error
              : theme.colorScheme.outline,
        ),
      ),
    );
  }

  String _subtitle(bool overdue) {
    final parts = <String>[task.priority.label];
    final due = task.dueDate;
    if (due != null) {
      parts.add('الاستحقاق ${formatDate(due)}');
    }
    if (overdue) parts.add('متأخرة');
    return parts.join(' · ');
  }
}
