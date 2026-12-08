import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:equatable/equatable.dart';

/// The public holidays loaded so far, by year.
class HolidaysState extends Equatable {
  const HolidaysState({
    this.byYear = const {},
    this.loading = const {},
    this.failedYears = const {},
    this.cachedYears = const {},
  });

  final Map<int, List<PublicHoliday>> byYear;

  /// Years being fetched.
  final Set<int> loading;

  /// Years that could not be loaded (offline with nothing saved). The
  /// calendar works without them.
  final Set<int> failedYears;

  /// Years shown from the copy saved on the phone (service unreachable).
  final Set<int> cachedYears;

  /// The holiday on [day], if any.
  PublicHoliday? holidayOn(DateTime day) {
    for (final h in byYear[day.year] ?? const <PublicHoliday>[]) {
      if (h.date == day) return h;
    }
    return null;
  }

  /// Every holiday day loaded (for the calendar dots).
  Set<DateTime> get days => {
        for (final list in byYear.values)
          for (final h in list) h.date,
      };

  HolidaysState copyWith({
    Map<int, List<PublicHoliday>>? byYear,
    Set<int>? loading,
    Set<int>? failedYears,
    Set<int>? cachedYears,
  }) =>
      HolidaysState(
        byYear: byYear ?? this.byYear,
        loading: loading ?? this.loading,
        failedYears: failedYears ?? this.failedYears,
        cachedYears: cachedYears ?? this.cachedYears,
      );

  @override
  List<Object?> get props => [byYear, loading, failedYears, cachedYears];
}
