import 'dart:convert';
import 'dart:io';

import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/features/planner/data/holidays_cache.dart';
import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:darna_app/features/planner/data/nager_holidays_repository.dart';
import 'package:darna_app/features/planner/data/sqflite_holidays_cache.dart';
import 'package:darna_app/features/planner/logic/holidays_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/test_database.dart';

/// What Nager.Date answers for Algeria (only the fields the app reads,
/// plus one it ignores), deliberately out of order.
const _body2026 = '''
[
  {"date": "2026-07-05", "localName": "عيد الاستقلال", "name": "Independence Day", "countryCode": "DZ"},
  {"date": "2026-01-01", "localName": "رأس السنة الميلادية", "name": "New Year's Day", "countryCode": "DZ"},
  {"date": "2026-01-12", "localName": "يناير", "name": "Amazigh New Year", "countryCode": "DZ"},
  {"date": "2026-05-01", "localName": "عيد العمال", "name": "Labour Day", "countryCode": "DZ"},
  {"date": "2026-11-01", "localName": "عيد الثورة", "name": "Revolution Day", "countryCode": "DZ"}
]''';

http.Response _ok(String body) => http.Response.bytes(
      utf8.encode(body),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// A client that is offline.
final _offline =
    MockClient((_) async => throw const SocketException('Failed host lookup'));

void main() {
  group('NagerHolidaysRepository', () {
    test('asks Nager.Date for the year and country', () async {
      Uri? asked;
      final repo = NagerHolidaysRepository(
        MockClient((request) async {
          asked = request.url;
          return _ok('[]');
        }),
        InMemoryHolidaysCache(),
      );
      await repo.fetchYear(2026);
      expect(asked.toString(),
          'https://date.nager.at/api/v3/PublicHolidays/2026/DZ');
    });

    test('reads the holidays in date order and saves them', () async {
      final cache = InMemoryHolidaysCache();
      final repo =
          NagerHolidaysRepository(MockClient((_) async => _ok(_body2026)), cache);

      final result = await repo.fetchYear(2026);

      expect(result.fromCache, isFalse);
      expect(result.holidays.map((h) => h.name), [
        "New Year's Day",
        'Amazigh New Year',
        'Labour Day',
        'Independence Day',
        'Revolution Day',
      ]);
      expect(result.holidays[3].date, DateTime(2026, 7, 5));
      expect(result.holidays[3].localName, 'عيد الاستقلال');
      expect(await cache.load(country: 'DZ', year: 2026), result.holidays);
    });

    test('offline: shows the saved copy', () async {
      final cache = InMemoryHolidaysCache();
      await NagerHolidaysRepository(
              MockClient((_) async => _ok(_body2026)), cache)
          .fetchYear(2026);

      final result =
          await NagerHolidaysRepository(_offline, cache).fetchYear(2026);

      expect(result.fromCache, isTrue);
      expect(result.holidays, hasLength(5));
    });

    test('server error: shows the saved copy', () async {
      final cache = InMemoryHolidaysCache();
      await cache.save(country: 'DZ', year: 2026, holidays: [
        PublicHoliday(date: DateTime(2026, 7, 5), name: 'Independence Day'),
      ]);
      final repo = NagerHolidaysRepository(
          MockClient((_) async => http.Response('oops', 500)), cache);

      final result = await repo.fetchYear(2026);
      expect(result.fromCache, isTrue);
      expect(result.holidays.single.name, 'Independence Day');
    });

    test('offline with nothing saved: a "no connection" error', () async {
      final repo = NagerHolidaysRepository(_offline, InMemoryHolidaysCache());
      await expectLater(
        repo.fetchYear(2026),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', AppError.noConnection)),
      );
    });

    test('a bad answer with nothing saved is an error, not a crash',
        () async {
      final repo = NagerHolidaysRepository(
          MockClient((_) async => _ok('{"not": "a list"}')),
          InMemoryHolidaysCache());
      await expectLater(repo.fetchYear(2026), throwsA(isA<AppException>()));
    });
  });

  group('SqfliteHolidaysCache', () {
    test('saves and loads a year, replacing the old copy', () async {
      final db = await openTestDatabase();
      addTearDown(db.close);
      final cache = SqfliteHolidaysCache(db);
      final h2026 = (jsonDecode(_body2026) as List)
          .map((e) => PublicHoliday.fromJson(e as Map<String, dynamic>))
          .toList();
      final h2027 = [
        PublicHoliday(date: DateTime(2027, 7, 5), name: 'Independence Day'),
      ];

      await cache.save(country: 'DZ', year: 2026, holidays: h2026);
      await cache.save(country: 'DZ', year: 2027, holidays: h2027);
      expect(await cache.load(country: 'DZ', year: 2026), hasLength(5));
      expect(await cache.load(country: 'DZ', year: 2027), h2027);
      expect(await cache.load(country: 'TN', year: 2026), isEmpty);

      await cache.save(country: 'DZ', year: 2026, holidays: h2026.take(2).toList());
      final reloaded = await cache.load(country: 'DZ', year: 2026);
      // The first two of the (unsorted) answer, loaded back in date order.
      expect(reloaded.map((h) => h.name), ["New Year's Day", 'Independence Day']);
      expect(reloaded.first.localName, 'رأس السنة الميلادية');
    });
  });

  group('HolidaysCubit', () {
    final independence =
        PublicHoliday(date: DateTime(2026, 7, 5), name: 'Independence Day');

    test('loads a year once and finds a day', () async {
      var calls = 0;
      final cubit = HolidaysCubit(_CountingRepository(
          () => calls++, StaticHolidaysRepository([independence])));
      addTearDown(cubit.close);

      await Future.wait([cubit.loadYear(2026), cubit.loadYear(2026)]);
      await cubit.loadYear(2026);

      expect(calls, 1);
      expect(cubit.state.holidayOn(DateTime(2026, 7, 5)), independence);
      expect(cubit.state.holidayOn(DateTime(2026, 7, 6)), isNull);
      expect(cubit.state.days, {DateTime(2026, 7, 5)});
      expect(cubit.state.loading, isEmpty);
    });

    test('marks years shown from the saved copy', () async {
      final cache = InMemoryHolidaysCache();
      await cache.save(country: 'DZ', year: 2026, holidays: [independence]);
      final cubit = HolidaysCubit(NagerHolidaysRepository(_offline, cache));
      addTearDown(cubit.close);

      await cubit.loadYear(2026);
      expect(cubit.state.cachedYears, {2026});
      expect(cubit.state.holidayOn(DateTime(2026, 7, 5)), independence);
    });

    test('a failed year is recorded and tried again later', () async {
      var online = false;
      final cubit = HolidaysCubit(NagerHolidaysRepository(
        MockClient((_) async {
          if (!online) throw const SocketException('offline');
          return _ok(_body2026);
        }),
        InMemoryHolidaysCache(),
      ));
      addTearDown(cubit.close);

      await cubit.loadYear(2026);
      expect(cubit.state.failedYears, {2026});
      expect(cubit.state.days, isEmpty);

      online = true;
      await cubit.loadYear(2026);
      expect(cubit.state.failedYears, isEmpty);
      expect(cubit.state.days, hasLength(5));
    });
  });

  group('holiday names', () {
    test('known holidays are translated, others shown as sent', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final fr = await AppLocalizations.delegate.load(const Locale('fr'));
      final ar = await AppLocalizations.delegate.load(const Locale('ar'));
      PublicHoliday h(String name) =>
          PublicHoliday(date: DateTime(2026), name: name);

      expect(en.holiday(h('Independence Day')), 'Independence Day');
      expect(fr.holiday(h('Independence Day')), 'Fête de l’Indépendance');
      expect(ar.holiday(h('Independence Day')), 'عيد الاستقلال');
      expect(fr.holiday(h('Amazigh New Year')), contains('Yennayer'));
      expect(ar.holiday(h('Some New Day')), 'Some New Day');
    });
  });
}

class _CountingRepository implements HolidaysRepository {
  _CountingRepository(this._onCall, this._inner);

  final void Function() _onCall;
  final HolidaysRepository _inner;

  @override
  Future<HolidaysResult> fetchYear(int year) {
    _onCall();
    return _inner.fetchYear(year);
  }
}
