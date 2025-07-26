// lib/omni_calendar_view.dart

import 'package:flutter/material.dart';
import 'src/controller/omni_calendar_controller.dart';
import 'src/ui/calendar_grid.dart';
import 'src/ui/calendar_header.dart';
import 'src/ui/weekday_row.dart';
import 'src/utils/localization_util.dart';

export 'src/controller/omni_calendar_controller.dart';

class OmniCalendarView extends StatefulWidget {
  /// 控制器，用于外部控制和状态查询
  final OmniCalendarController controller;

  /// 是否显示非本月的日期
  final bool showSurroundingDays;

  /// 是否显示农历 (仅在中文环境下有效)
  final bool showLunar;

  /// 语言环境
  final Locale locale;

  /// 顶部年月被点击时的回调
  final VoidCallback? onHeaderTap;

  /// 日期被单击时的回调
  final ValueChanged<DateTime>? onDateSelected;

  /// 日期范围被选择时的回调
  final ValueChanged<DateTimeRange>? onDateRangeSelected;

  /// 月份因滑动而改变时的回调
  final ValueChanged<DateTime>? onMonthChanged;

  const OmniCalendarView({
    super.key,
    required this.controller,
    this.showSurroundingDays = true,
    this.showLunar = false,
    this.locale = const Locale('zh', 'CN'),
    this.onHeaderTap,
    this.onDateSelected,
    this.onDateRangeSelected,
    this.onMonthChanged,
  });

  @override
  State<OmniCalendarView> createState() => _OmniCalendarViewState();
}

class _OmniCalendarViewState extends State<OmniCalendarView> {
  late final PageController _pageController;
  static const int _initialPage = 6000; // 一个足够大的初始页面以支持双向滑动

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _calculateInitialPage());
    widget.controller.addListener(_onControllerUpdate);
    // 将初始配置同步到控制器
    widget.controller.toggleLunar(widget.showLunar);
  }

  @override
  void didUpdateWidget(covariant OmniCalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerUpdate);
      widget.controller.addListener(_onControllerUpdate);
    }
    // 如果外部控件的showLunar属性改变，则更新控制器
    if (widget.showLunar != oldWidget.showLunar) {
      widget.controller.toggleLunar(widget.showLunar);
    }
    // 如果语言环境改变，只需重建即可
    if (widget.locale != oldWidget.locale) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _pageController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    final displayedMonth = widget.controller.displayedDate;
    final currentPageMonth = _getDateForPage(_pageController.page!.round());

    if (displayedMonth.year != currentPageMonth.year ||
        displayedMonth.month != currentPageMonth.month) {
      final targetPage = _calculatePageForDate(displayedMonth);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(targetPage);
      }
    }
    // 控制器的notifyListeners会触发消费者的重建，
    // 但我们在这里调用setState以确保在需要时整个控件树都会重建。
    setState(() {});
  }

  int _calculateInitialPage() {
    return _calculatePageForDate(widget.controller.displayedDate);
  }

  int _calculatePageForDate(DateTime date) {
    final referenceDate = DateTime(1970, 1);
    final monthsDifference =
        (date.year - referenceDate.year) * 12 + date.month - referenceDate.month;
    return _initialPage + monthsDifference;
  }

  DateTime _getDateForPage(int page) {
    final referenceDate = DateTime(1970, 1);
    final monthsSinceReference = page - _initialPage;
    return DateTime(referenceDate.year,
        referenceDate.month + monthsSinceReference, 1);
  }

  /// 检查是否需要翻页，如果需要则执行动画
  void _handlePageTransition(DateTime targetDate) {
    // 仅当年月不同时才进行翻页
    if (targetDate.year != widget.controller.displayedDate.year ||
        targetDate.month != widget.controller.displayedDate.month) {
      // 需要延迟执行，以等待控制器状态更新完毕
      Future.delayed(const Duration(milliseconds: 50), () {
        if (!_pageController.hasClients) return;
        _pageController.animateToPage(
          _calculatePageForDate(targetDate),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final localizations = OmniLocalizations(widget.locale);
    final isLunarVisible = widget.showLunar && localizations.isChinese;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CalendarHeader(
          controller: widget.controller,
          onHeaderTap: widget.onHeaderTap,
          locale: widget.locale,
        ),
        WeekdayRow(locale: widget.locale),
        LayoutBuilder(
          builder: (context, constraints) {
            // 动态计算高度
            final double cellAspectRatio = isLunarVisible ? 0.9 : 1.2;
            final double calendarHeight = (constraints.maxWidth / 7) * 6 / cellAspectRatio;
            print("calendarHeight$calendarHeight");
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: calendarHeight,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (page) {
                  final newMonth = _getDateForPage(page);
                  widget.controller.setDisplayedDate(newMonth);
                  widget.onMonthChanged?.call(newMonth);
                },
                itemBuilder: (context, index) {
                  final month = _getDateForPage(index);
                  return CalendarGrid(
                    month: month,
                    controller: widget.controller,
                    showSurroundingDays: widget.showSurroundingDays,
                    locale: widget.locale,
                    onDateSelected: (date) {
                      widget.controller.selectDate(date);
                      widget.onDateSelected?.call(date);
                      _handlePageTransition(date);
                    },
                    onDateLongPressed: (date) {
                      widget.controller.handleLongPress(date);
                      if (widget.onDateRangeSelected != null && widget.controller.selectedDateRange != null) {
                        widget.onDateRangeSelected!(widget.controller.selectedDateRange!);
                      }
                      _handlePageTransition(date);
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
