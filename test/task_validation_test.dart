import 'package:flutter_test/flutter_test.dart';
import 'package:my_tasks/models/task_validation.dart';

void main() {
  group('validateTitle', () {
    test('rejects an empty or whitespace title', () {
      expect(validateTitle(null), isNotNull);
      expect(validateTitle(''), isNotNull);
      expect(validateTitle('   '), isNotNull);
    });

    test('rejects a title shorter than three letters', () {
      expect(validateTitle('ab'), isNotNull);
    });

    test('rejects a title longer than eighty letters', () {
      expect(validateTitle('a' * 81), isNotNull);
    });

    test('accepts a normal title and ignores surrounding spaces', () {
      expect(validateTitle('  buy milk  '), isNull);
    });
  });

  group('validateDueDate', () {
    final today = DateTime(2026, 12, 20, 9);

    test('an empty date is allowed because the field is optional', () {
      expect(validateDueDate('', today), isNull);
      expect(validateDueDate(null, today), isNull);
    });

    test('rejects a broken format', () {
      expect(validateDueDate('31/12/2026', today), isNotNull);
    });

    test('rejects yesterday and accepts today and later', () {
      expect(validateDueDate('2026-12-19', today), isNotNull);
      expect(validateDueDate('2026-12-20', today), isNull);
      expect(validateDueDate('2026-12-31', today), isNull);
    });

    test('parseDueDate turns text into a date or null', () {
      expect(parseDueDate('2026-12-31'), DateTime(2026, 12, 31));
      expect(parseDueDate(''), isNull);
      expect(parseDueDate('not a date'), isNull);
    });
  });

  test('formatDate pads month and day', () {
    expect(formatDate(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
