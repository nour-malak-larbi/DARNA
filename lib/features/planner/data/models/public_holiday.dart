import 'package:darna_app/core/database/db_codec.dart';
import 'package:equatable/equatable.dart';

/// A public holiday from the Nager.Date service (names in English; the
/// screens translate the known ones).
class PublicHoliday extends Equatable {
  const PublicHoliday({
    required this.date,
    required this.name,
    this.localName = '',
  });

  /// The day, without time.
  final DateTime date;
  final String name;
  final String localName;

  /// One item of `GET /api/v3/PublicHolidays/{year}/{country}`.
  factory PublicHoliday.fromJson(Map<String, dynamic> json) => PublicHoliday(
        date: parseDbDate(json['date']),
        name: json['name'] as String,
        localName: (json['localName'] as String?) ?? '',
      );

  /// A row of the `holidays_cache` table.
  Map<String, Object?> toMap({required String country}) => {
        'country': country,
        'date': dbDate(date),
        'name': name,
        'local_name': localName,
      };

  factory PublicHoliday.fromMap(Map<String, Object?> row) => PublicHoliday(
        date: parseDbDate(row['date']),
        name: row['name'] as String,
        localName: row['local_name'] as String? ?? '',
      );

  @override
  List<Object?> get props => [date, name, localName];
}
