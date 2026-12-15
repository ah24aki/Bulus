import 'package:flutter_test/flutter_test.dart';
import 'package:bulus/utils.dart';

void main() {
  test('formatTime pads hours and minutes', () {
    expect(formatTime(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });

  test('formatDate uses Turkish month names', () {
    expect(formatDate(DateTime(2026, 12, 10)), '10 Aralık 2026');
  });

  test('monthShort returns three upper-case letters', () {
    expect(monthShort(DateTime(2026, 12, 10)), 'ARA');
  });

  test('isPast detects past and future times', () {
    final now = DateTime.now();
    expect(isPast(now.subtract(const Duration(hours: 1))), isTrue);
    expect(isPast(now.add(const Duration(hours: 1))), isFalse);
  });

  test('every category has its own color', () {
    final colors = kCategories.map(categoryColor).toSet();
    expect(colors.length, kCategories.length);
  });
}
