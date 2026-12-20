/// Validation rules for the task form. They are plain functions so they can be
/// tested without a widget tree, and reused by the form and by the store.
String? validateTitle(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'العنوان مطلوب';
  if (text.length < 3) return 'العنوان قصير جدًا: ثلاثة أحرف على الأقل';
  if (text.length > 80) return 'العنوان طويل جدًا: ثمانون حرفًا كحد أقصى';
  return null;
}

/// A due date is optional. When the user types one it must be a real date in
/// the shape 2026-12-31 and not before today.
String? validateDueDate(String? value, DateTime today) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final date = DateTime.tryParse(text);
  if (date == null) return 'صيغة التاريخ غير صحيحة: استخدم 2026-12-31';
  final startOfToday = DateTime(today.year, today.month, today.day);
  if (date.isBefore(startOfToday)) return 'التاريخ في الماضي';
  return null;
}

DateTime? parseDueDate(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return DateTime.tryParse(text);
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
