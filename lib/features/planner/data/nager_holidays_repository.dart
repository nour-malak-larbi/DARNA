import 'dart:convert';

import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/planner/data/holidays_cache.dart';
import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:http/http.dart' as http;

/// Algeria's public holidays from the free Nager.Date service (no key):
/// `GET https://date.nager.at/api/v3/PublicHolidays/{year}/DZ`.
///
/// Each successful answer is saved in [HolidaysCache]. When the service
/// can't be reached (offline, server error, bad answer), the saved copy is
/// returned with `fromCache: true`.
///
/// Known limitation: the service lists only Algeria's fixed-date holidays
/// (no Eid, whose date follows the lunar calendar).
class NagerHolidaysRepository implements HolidaysRepository {
  NagerHolidaysRepository(
    this._client,
    this._cache, {
    this.country = 'DZ',
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final HolidaysCache _cache;
  final String country;
  final Duration timeout;

  static Uri urlFor(int year, String country) =>
      Uri.https('date.nager.at', '/api/v3/PublicHolidays/$year/$country');

  @override
  Future<HolidaysResult> fetchYear(int year) async {
    try {
      final response =
          await _client.get(urlFor(year, country)).timeout(timeout);
      if (response.statusCode != 200) {
        throw AppException(AppError.unknown, 'HTTP ${response.statusCode}');
      }
      final holidays = (jsonDecode(response.body) as List)
          .map((e) => PublicHoliday.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      await _cache.save(country: country, year: year, holidays: holidays);
      return HolidaysResult(holidays);
    } catch (e) {
      final saved = await _cache.load(country: country, year: year);
      if (saved.isNotEmpty) return HolidaysResult(saved, fromCache: true);
      throw AppException.from(e);
    }
  }
}
