import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/task.dart';
import '../models/task_validation.dart';
import '../state/task_store.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.store});

  final TaskStore store;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _due = TextEditingController();
  TaskPriority _priority = TaskPriority.normal;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _due.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.add(
      title: _title.text,
      notes: _notes.text,
      priority: _priority,
      dueDate: parseDueDate(_due.text),
    );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مهمة جديدة')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'العنوان'),
              textInputAction: TextInputAction.next,
              validator: validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TaskPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'الأولوية'),
              items: [
                for (final priority in TaskPriority.values)
                  DropdownMenuItem(
                    value: priority,
                    child: Text(priority.label),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _priority = value ?? TaskPriority.normal),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _due,
              decoration: const InputDecoration(
                labelText: 'تاريخ الاستحقاق (اختياري)',
                hintText: '2026-12-31',
              ),
              validator: (value) => validateDueDate(value, DateTime.now()),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
