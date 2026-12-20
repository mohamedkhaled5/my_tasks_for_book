import 'package:material_ui/material_ui.dart';

import 'data/task_repository.dart';
import 'models/task.dart';
import 'routing/app_router.dart';
import 'state/task_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = TaskStore(
    repository: InMemoryTaskRepository([
      Task(
        id: 'seed1',
        title: 'اقرأ الفصل الخامس عشر',
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
      Task(id: 'seed2', title: 'راجع طلب الدمج 214', done: true),
    ]),
  );
  await store.load();
  runApp(MyTasksApp(store: store));
}

class MyTasksApp extends StatefulWidget {
  const MyTasksApp({super.key, required this.store});

  final TaskStore store;

  @override
  State<MyTasksApp> createState() => _MyTasksAppState();
}

class _MyTasksAppState extends State<MyTasksApp> {
  late final router = buildRouter(widget.store);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => MaterialApp.router(
        title: 'مهامي',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: widget.store.themeMode,
        routerConfig: router,
      ),
    );
  }
}
