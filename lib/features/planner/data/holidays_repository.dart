import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:equatable/equatable.dart';

/// A year of holidays, and whether they come from the copy saved on the
/// phone (the service could not be reached).
class HolidaysResult extends Equatable {
  const HolidaysResult(this.holidays, {this.fromCache = false});

  final List<PublicHoliday> holidays;
  final bool fromCache;

  @override
  List<Object?> get props => [holidays, fromCache];
}

/// Algeria's public holidays.
abstract class HolidaysRepository {
  /// The holidays of [year]. Throws `AppException` when the service can't
  /// be reached and nothing was saved for that year.
  Future<HolidaysResult> fetchYear(int year);
}

/// Fixed holidays, without network (tests, and the default in memory).
class StaticHolidaysRepository implements HolidaysRepository {
  const StaticHolidaysRepository([this.holidays = const []]);

  final List<PublicHoliday> holidays;

  @override
  Future<HolidaysResult> fetchYear(int year) async => HolidaysResult(
        holidays.where((h) => h.date.year == year).toList(),
      );
}
