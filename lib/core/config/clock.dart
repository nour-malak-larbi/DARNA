/// Where "today" comes from.
///
/// The app uses [SystemClock]; tests use [FixedClock] so dates such as
/// "overdue" or "due in 2 days" are always the same.
abstract class Clock {
  const Clock();

  /// Today's date, with no time part (midnight).
  DateTime get today;
}

/// The real current date.
class SystemClock extends Clock {
  const SystemClock();

  @override
  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}

/// Always the same date (for tests and demos).
class FixedClock extends Clock {
  FixedClock(DateTime date) : today = DateTime(date.year, date.month, date.day);

  @override
  final DateTime today;
}
