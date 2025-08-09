// lib/src/controller/omni_calendar_controller.dart
import 'package:flutter/material.dart';

enum SelectionType { single, range }

class OmniCalendarController extends ChangeNotifier {
  // 内部状态
  DateTime _displayedDate;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _showLunar = true;
  SelectionType _selectionType = SelectionType.single;

  OmniCalendarController({DateTime? initialDate})
      : _displayedDate = initialDate ?? DateTime.now() {
    // 设置初始选中日期为当天
    _startDate = DateTime(
        _displayedDate.year, _displayedDate.month, _displayedDate.day);
  }

  // 外部查询的Getters
  DateTime get displayedDate => _displayedDate;
  DateTime? get selectedDate => (_selectionType == SelectionType.single) ? _startDate : null;
  DateTimeRange? get selectedDateRange =>
      _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null;
  bool get showLunar => _showLunar;
  SelectionType get selectionType => _selectionType;

  // 外部控制的方法
  void jumpToDate(DateTime date) {
    _displayedDate = DateTime(date.year, date.month, 1);
    notifyListeners();
  }

  // 内部方法，由UI/控件调用
  void toggleLunar(bool value) {
    if (_showLunar != value) {
      _showLunar = value;
      notifyListeners();
    }
  }

  void setDisplayedDate(DateTime date) {
    _displayedDate = DateTime(date.year, date.month, 1);
    // 由PageView滑动调用，它会触发重建。我们通知监听器以确保Header文本更新。
    notifyListeners();
  }

  void selectDate(DateTime date) {
    // Case 1: 当前已选定一个完整的范围。
    // 任何新的点击都将重置选择，并将当前点击的日期作为新的单选起点。
    if (_startDate != null && _endDate != null) {
      _selectionType = SelectionType.single;
      _startDate = date;
      _endDate = null;
    }
    // Case 2: 当前只有一个起始点被选中（单选模式）。
    // 新的点击将与该起始点形成一个范围。
    else if (_startDate != null) {
      _selectionType = SelectionType.range;
      // 比较新点击的日期和已有的起始点，确保 _startDate 在前
      if (date.isBefore(_startDate!)) {
        _endDate = _startDate;
        _startDate = date;
      } else {
        _endDate = date;
      }
    }
    // Case 3: 当前没有任何日期被选中。
    // 将当前点击的日期作为单选的起点。
    else {
      _selectionType = SelectionType.single;
      _startDate = date;
      _endDate = null;
    }
    notifyListeners();
  }
}
