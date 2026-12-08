import 'package:darna_app/features/planner/data/models/public_holiday.dart';

/// Where fetched holidays are saved, so the calendar shows them offline.
abstract class HolidaysCache {
  Future<List<PublicHoliday>> load({required String country, required int year});

  /// Replaces what was saved for that country and year.
  Future<void> save({
    required String country,
    required int year,
    required List<PublicHoliday> holidays,
  });
}

/// Kept in memory (web/desktop and tests): lost when the app closes.
class InMemoryHolidaysCache implements HolidaysCache {
  final _byKey = <String, List<PublicHoliday>>{};

  @override
  Future<List<PublicHoliday>> load({
    required String country,
    required int year,
  }) async =>
      List.unmodifiable(_byKey['$country/$year'] ?? const []);

  @override
  Future<void> save({
    required String country,
    required int year,
    required List<PublicHoliday> holidays,
  }) async =>
      _byKey['$country/$year'] = List.of(holidays);
}
