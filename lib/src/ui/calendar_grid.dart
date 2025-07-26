// lib/src/ui/calendar_grid.dart

import 'package:flutter/material.dart';
import 'package:omni_calendar_view/src/controller/omni_calendar_controller.dart';
import 'package:omni_calendar_view/src/models/calendar_day.dart';
import 'package:omni_calendar_view/src/utils/localization_util.dart';
import 'package:omni_calendar_view/src/utils/lunar_util.dart';

class CalendarGrid extends StatelessWidget {
  final DateTime month;
  final OmniCalendarController controller;
  final bool showSurroundingDays;
  final Locale locale;
  final Function(DateTime) onDateSelected;
  final Function(DateTime) onDateLongPressed;

  const CalendarGrid({
    super.key,
    required this.month,
    required this.controller,
    required this.showSurroundingDays,
    required this.locale,
    required this.onDateSelected,
    required this.onDateLongPressed,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = OmniLocalizations(locale);
    final isLunarVisible = controller.showLunar && localizations.isChinese;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final days = _generateMonthDays();
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: isLunarVisible ? 0.9 : 1.2,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            if (!day.isCurrentMonth && !showSurroundingDays) {
              return const SizedBox.shrink();
            }
            return _buildDayCell(day, isLunarVisible);
          },
        );
      },
    );
  }

  Widget _buildDayCell(CalendarDay day, bool isLunarVisible) {
    BoxDecoration decoration = const BoxDecoration();
    Color textColor = day.isCurrentMonth ? Colors.black : Colors.grey.shade400;
    double fontSize = 14;
    FontWeight fontWeight = FontWeight.bold;

    final isToday = DateUtils.isSameDay(day.date, DateTime.now());

    // 范围选择的背景样式
    if (day.isInRange) {
      decoration = BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.zero,
      );
    }
    if (day.isStartDate) {
      decoration = BoxDecoration(
        color: day.isEndDate ? Colors.blue.shade300 : Colors.blue.shade100,
        shape: day.isEndDate ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: day.isEndDate
            ? null
            : const BorderRadius.horizontal(left: Radius.circular(50)),
      );
    }
    if (day.isEndDate) {
      decoration = BoxDecoration(
        color: day.isStartDate ? Colors.blue.shade300 : Colors.blue.shade100,
        shape: day.isStartDate ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: day.isStartDate
            ? null
            : const BorderRadius.horizontal(right: Radius.circular(50)),
      );
    }

    // 单选或端点的样式会覆盖范围样式
    if (day.isSelected) {
      decoration = BoxDecoration(
        color: Colors.blue.shade300,
        shape: BoxShape.circle,
      );
      textColor = Colors.white;
      fontSize = 16;
    } else if (day.isStartDate || day.isEndDate) {
      textColor = Colors.white;
      fontSize = 16;
    } else if (day.isInRange) {
      textColor = Colors.blue.shade800;
    }

    // 未选中时的“今天”样式
    if (isToday && !day.isSelected && !day.isInRange && !day.isStartDate && !day.isEndDate) {
      textColor = Colors.blue.shade300;
    }

    return GestureDetector(
      onTap: () => onDateSelected(day.date),
      onLongPress: () => onDateLongPressed(day.date),
      child: Container(
        decoration: decoration,
        margin: day.isInRange && !day.isStartDate && !day.isEndDate
            ? const EdgeInsets.symmetric(vertical: 4.5) // 为范围内的日期添加垂直边距，使其看起来像一个条带
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.date.day}',
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: fontWeight,
              ),
            ),
            if (isLunarVisible && day.lunarDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  day.lunarDate,
                  style: TextStyle(
                    fontSize: 10,
                    color: day.isInRange || day.isSelected || day.isStartDate || day.isEndDate
                        ? textColor.withOpacity(0.8)
                        : (day.isCurrentMonth ? Colors.grey.shade600 : Colors.grey.shade400),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<CalendarDay> _generateMonthDays() {
    final List<CalendarDay> days = [];
    final firstDayOfMonth = DateTime(month.year, month.month, 1);

    final firstWeekday = firstDayOfMonth.weekday % 7;
    final startDate = firstDayOfMonth.subtract(Duration(days: firstWeekday));

    for (int i = 0; i < 42; i++) {
      final date = startDate.add(Duration(days: i));
      final isCurrentMonth = date.month == month.month;

      final day = CalendarDay(
        date: date,
        isCurrentMonth: isCurrentMonth,
        lunarDate: LunarUtil.getLunarDayString(date),
      );

      // 更新选择状态
      if (controller.selectionType == SelectionType.single && controller.selectedDate != null) {
        day.isSelected = DateUtils.isSameDay(date, controller.selectedDate);
      } else if (controller.selectionType == SelectionType.range && controller.selectedDateRange != null) {
        final range = controller.selectedDateRange!;
        day.isStartDate = DateUtils.isSameDay(date, range.start);
        day.isEndDate = DateUtils.isSameDay(date, range.end);
        day.isInRange = date.isAfter(range.start) && date.isBefore(range.end);
        day.isSelected = day.isStartDate || day.isEndDate;
      }

      days.add(day);
    }
    return days;
  }
}
