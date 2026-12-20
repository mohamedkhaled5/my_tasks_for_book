import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../state/task_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final tasks = store.visibleTasks;
        return Scaffold(
          appBar: AppBar(
            title: const Text('مهامي'),
            actions: [
              IconButton(
                onPressed: store.toggleTheme,
                icon: const Icon(Icons.contrast),
                tooltip: 'تبديل المظهر',
              ),
            ],
          ),
          body: Column(
            children: [
              _Counters(store: store),
              _FilterBar(store: store),
              Expanded(
                child: tasks.isEmpty
                    ? EmptyState(
                        title: store.totalCount == 0
                            ? 'لا مهام بعد'
                            : 'لا شيء في هذا التصنيف',
                        body: store.totalCount == 0
                            ? 'اضغط الزر أسفل الشاشة لتضيف أول مهمة.'
                            : 'غيّر التصنيف أو أضف مهمة جديدة.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return TaskTile(
                            task: task,
                            onToggle: () => store.toggle(task.id),
                            onOpen: () => context.go('/task/${task.id}'),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.go('/new'),
            icon: const Icon(Icons.add),
            label: const Text('مهمة جديدة'),
          ),
        );
      },
    );
  }
}

class _Counters extends StatelessWidget {
  const _Counters({required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Text('الكل ${store.totalCount}', style: theme.textTheme.labelLarge),
          const SizedBox(width: 16),
          Text(
            'مفتوحة ${store.openCount}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'منجزة ${store.doneCount}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final filter in TaskFilter.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(switch (filter) {
                  TaskFilter.all => 'الكل',
                  TaskFilter.open => 'مفتوحة',
                  TaskFilter.done => 'منجزة',
                }),
                selected: store.filter == filter,
                onSelected: (_) => store.setFilter(filter),
              ),
            ),
        ],
      ),
    );
  }
}
