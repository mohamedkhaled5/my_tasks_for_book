import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/task.dart';
import '../models/task_validation.dart';
import '../state/task_store.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.store, required this.id});

  final TaskStore store;
  final String id;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final task = store.byId(id);
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('مهمة غير موجودة')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('هذه المهمة حُذفت.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('العودة إلى القائمة'),
                  ),
                ],
              ),
            ),
          );
        }
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('تفاصيل المهمة'),
            actions: [
              IconButton(
                tooltip: 'حذف',
                onPressed: () {
                  store.remove(task.id);
                  context.go('/');
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(task.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text('الأولوية: ${task.priority.label}')),
                  Chip(
                    label: Text(task.done ? 'منجزة' : 'مفتوحة'),
                    backgroundColor: task.done
                        ? theme.colorScheme.primaryContainer
                        : null,
                  ),
                  if (task.dueDate != null)
                    Chip(label: Text('الاستحقاق ${formatDate(task.dueDate!)}')),
                ],
              ),
              const SizedBox(height: 20),
              if (task.notes.isNotEmpty)
                Text(task.notes, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () => store.toggle(task.id),
                icon: Icon(task.done ? Icons.undo : Icons.check),
                label: Text(task.done ? 'إعادة إلى غير المنجزة' : 'وسم كمنجزة'),
              ),
            ],
          ),
        );
      },
    );
  }
}
