import 'package:darna_app/features/planner/data/holidays_cache.dart';
import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:sqflite/sqflite.dart';

/// Holidays saved in the local database (`holidays_cache` table).
class SqfliteHolidaysCache implements HolidaysCache {
  SqfliteHolidaysCache(this._db);

  final Database _db;

  @override
  Future<List<PublicHoliday>> load({
    required String country,
    required int year,
  }) async {
    final rows = await _db.query(
      'holidays_cache',
      where: 'country = ? AND date LIKE ?',
      whereArgs: [country, '$year-%'],
      orderBy: 'date',
    );
    return rows.map(PublicHoliday.fromMap).toList();
  }

  @override
  Future<void> save({
    required String country,
    required int year,
    required List<PublicHoliday> holidays,
  }) async {
    await _db.transaction((txn) async {
      await txn.delete(
        'holidays_cache',
        where: 'country = ? AND date LIKE ?',
        whereArgs: [country, '$year-%'],
      );
      for (final h in holidays) {
        await txn.insert('holidays_cache', h.toMap(country: country),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
