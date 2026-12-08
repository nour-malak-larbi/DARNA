import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/logic/holidays_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads Algeria's public holidays, a year at a time, for the calendars.
/// A failure only leaves that year without holidays; nothing else stops.
class HolidaysCubit extends Cubit<HolidaysState> {
  HolidaysCubit(this._repository) : super(const HolidaysState());

  final HolidaysRepository _repository;

  /// Loads [year] unless it is loaded or loading. A year that failed is
  /// tried again.
  Future<void> loadYear(int year) async {
    if (state.byYear.containsKey(year) || state.loading.contains(year)) return;
    emit(state.copyWith(
      loading: {...state.loading, year},
      failedYears: {...state.failedYears}..remove(year),
    ));
    try {
      final result = await _repository.fetchYear(year);
      if (isClosed) return;
      emit(state.copyWith(
        byYear: {...state.byYear, year: result.holidays},
        loading: {...state.loading}..remove(year),
        cachedYears: result.fromCache
            ? {...state.cachedYears, year}
            : ({...state.cachedYears}..remove(year)),
      ));
    } catch (e) {
      debugPrint('HolidaysCubit: $year not loaded: $e');
      if (isClosed) return;
      emit(state.copyWith(
        loading: {...state.loading}..remove(year),
        failedYears: {...state.failedYears, year},
      ));
    }
  }
}
