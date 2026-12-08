import 'package:darna_app/core/config/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FixedClock returns its date without a time part', () {
    final clock = FixedClock(DateTime(2026, 6, 16, 14, 30));
    expect(clock.today, DateTime(2026, 6, 16));
  });

  test('SystemClock returns today\'s date at midnight', () {
    final now = DateTime.now();
    final today = const SystemClock().today;
    expect(today, DateTime(now.year, now.month, now.day));
    expect([today.hour, today.minute, today.second, today.millisecond],
        [0, 0, 0, 0]);
  });
}
