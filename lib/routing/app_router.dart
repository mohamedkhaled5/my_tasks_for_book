import 'package:go_router/go_router.dart';

import '../screens/task_detail_screen.dart';
import '../screens/task_form_screen.dart';
import '../screens/tasks_screen.dart';
import '../state/task_store.dart';

GoRouter buildRouter(TaskStore store) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => TasksScreen(store: store),
      ),
      GoRoute(
        path: '/new',
        builder: (context, state) => TaskFormScreen(store: store),
      ),
      GoRoute(
        path: '/task/:id',
        builder: (context, state) =>
            TaskDetailScreen(store: store, id: state.pathParameters['id']!),
      ),
    ],
  );
}
