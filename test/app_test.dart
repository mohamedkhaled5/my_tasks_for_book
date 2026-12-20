import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_tasks/data/task_repository.dart';
import 'package:my_tasks/main.dart';
import 'package:my_tasks/state/task_store.dart';

Future<TaskStore> emptyStore() async {
  final store = TaskStore(repository: InMemoryTaskRepository());
  await store.load();
  return store;
}

void main() {
  testWidgets('the empty app shows its empty state', (tester) async {
    await tester.pumpWidget(MyTasksApp(store: await emptyStore()));
    await tester.pumpAndSettle();

    expect(find.text('لا مهام بعد'), findsOneWidget);
    expect(find.text('مهمة جديدة'), findsOneWidget);
  });

  testWidgets('adding a task through the form puts it in the list', (
    tester,
  ) async {
    final store = await emptyStore();
    await tester.pumpWidget(MyTasksApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'شراء الحليب');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('شراء الحليب'), findsOneWidget);
    expect(store.totalCount, 1);
  });

  testWidgets('an empty title is refused and nothing is added', (tester) async {
    final store = await emptyStore();
    await tester.pumpWidget(MyTasksApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('العنوان مطلوب'), findsOneWidget);
    expect(store.totalCount, 0);
  });

  testWidgets('tapping a task opens its detail page', (tester) async {
    final store = await emptyStore();
    store.add(title: 'راجع الفصل السابع عشر');
    await tester.pumpWidget(MyTasksApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('راجع الفصل السابع عشر'));
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل المهمة'), findsOneWidget);
    expect(find.text('وسم كمنجزة'), findsOneWidget);
  });
}
