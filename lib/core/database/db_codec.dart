/// How values are written to the local database.
///
/// - dates: text `YYYY-MM-DD` (no time, no time zone);
/// - money: whole DZD as an integer;
/// - yes/no: `0` / `1`.
library;

String dbDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime parseDbDate(Object? value) {
  final parts = (value as String).split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

DateTime? parseDbDateOrNull(Object? value) =>
    value == null ? null : parseDbDate(value);

int dbBool(bool value) => value ? 1 : 0;

bool parseDbBool(Object? value) => value == 1;
