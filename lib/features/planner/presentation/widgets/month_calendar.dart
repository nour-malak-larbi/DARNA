import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter/material.dart';

/// A month grid (Monday first) with previous/next buttons. Today is
/// outlined, the [selected] day is filled, and days in [activeDays] get a
/// gold dot. Used by the Planner tab and the Planner Calendar screen.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.activeDays,
    required this.onSelect,
    required this.onMonthChanged,
    this.selected,
    this.holidayDays = const {},
  });

  /// Public holidays (dates without time): the day number is drawn in
  /// red, with a red dot.
  final Set<DateTime> holidayDays;

  /// Any day of the month shown (only year and month are used).
  final DateTime month;
  final DateTime today;
  final DateTime? selected;

  /// Days with something planned (dates without time).
  final Set<DateTime> activeDays;
  final ValueChanged<DateTime> onSelect;

  /// Called with the first day of the new month.
  final ValueChanged<DateTime> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final weekdays = context.l10n.calWeekdays.split(',');
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cellCount = ((leading + daysInMonth) / 7).ceil() * 7;
    final days = [
      for (var i = 0; i < cellCount; i++)
        DateTime(month.year, month.month, 1 - leading + i),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E4DA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F4D46),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _MonthButton(
                buttonKey: 'previous-month',
                icon: Icons.chevron_left,
                onTap: () =>
                    onMonthChanged(DateTime(first.year, first.month - 1)),
              ),
              const SizedBox(width: 8),
              Text(
                formatMonthYear(first),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2E23),
                ),
              ),
              const SizedBox(width: 8),
              _MonthButton(
                buttonKey: 'next-month',
                icon: Icons.chevron_right,
                onTap: () =>
                    onMonthChanged(DateTime(first.year, first.month + 1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final d in weekdays)
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA0A89E),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var w = 0; w < days.length; w += 7)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  for (final day in days.sublist(w, w + 7))
                    _DayCell(
                      day: day,
                      inMonth: day.month == first.month,
                      isToday: day == today,
                      isSelected: day == selected,
                      hasActivity: activeDays.contains(day),
                      isHoliday: holidayDays.contains(day),
                      onTap: () => onSelect(day),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendItem(
                label: context.l10n.calLegendToday(formatShortDate(today)),
                outlined: true,
              ),
              _LegendItem(label: context.l10n.calLegendDot, outlined: false),
              if (holidayDays.isNotEmpty)
                _LegendItem(
                  label: context.l10n.holidayPublic,
                  outlined: false,
                  color: DarnaColors.errorForeground,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.buttonKey,
    required this.icon,
    required this.onTap,
  });

  final String buttonKey;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey(buttonKey),
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F3E8),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F09151B),
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        // Material chevrons already point the other way in Arabic.
        child: Icon(icon, size: 16, color: DarnaColors.textPrimary),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.hasActivity,
    required this.isHoliday,
    required this.onTap,
  });

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final bool hasActivity;
  final bool isHoliday;
  final VoidCallback onTap;

  String get _id =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final textColor = isSelected
        ? Colors.white
        : !inMonth
            ? DarnaColors.textSecondary.withValues(alpha: 0.5)
            : isHoliday
                ? DarnaColors.errorForeground
                : DarnaColors.textPrimary;
    return Expanded(
      child: GestureDetector(
        key: ValueKey('day-$_id'),
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: isSelected ? DarnaColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: isToday && !isSelected
                ? Border.all(color: DarnaColors.primary, width: 1.5)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      isSelected || isToday ? FontWeight.w700 : FontWeight.w400,
                  color: textColor,
                ),
              ),
              if (hasActivity || isHoliday)
                Positioned(
                  bottom: 3,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasActivity)
                        _Dot(
                          key: ValueKey('dot-$_id'),
                          color: isSelected
                              ? Colors.white
                              : DarnaColors.mutedGold,
                        ),
                      if (hasActivity && isHoliday) const SizedBox(width: 2),
                      if (isHoliday)
                        _Dot(
                          key: ValueKey('holiday-$_id'),
                          color: isSelected
                              ? Colors.white
                              : DarnaColors.errorForeground,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 4,
        height: 4,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.outlined,
    this.color = DarnaColors.mutedGold,
  });

  final String label;
  final bool outlined;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: outlined ? 10 : 6,
          height: outlined ? 10 : 6,
          decoration: BoxDecoration(
            color: outlined ? Colors.white : color,
            shape: outlined ? BoxShape.rectangle : BoxShape.circle,
            border: outlined
                ? Border.all(color: DarnaColors.primary, width: 1.5)
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w400,
            color: DarnaColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
