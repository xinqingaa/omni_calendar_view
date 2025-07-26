// lib/src/controller/omni_calendar_controller.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum SelectionType { single, range }

class OmniCalendarController extends ChangeNotifier {
  // 内部状态
  DateTime _displayedDate;
  DateTime? _selectedDate;
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _rangeAnchorDate; // 创建范围选择时的“锚点”日期
  bool _showLunar = true;
  SelectionType _selectionType = SelectionType.single;

  OmniCalendarController({DateTime? initialDate})
      : _displayedDate = initialDate ?? DateTime.now() {
    // 设置初始选中日期为当天
    _selectedDate = DateTime(
        _displayedDate.year, _displayedDate.month, _displayedDate.day);
  }

  // 外部查询的Getters
  DateTime get displayedDate => _displayedDate;
  DateTime? get selectedDate => _selectedDate;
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
    _selectionType = SelectionType.single;
    _selectedDate = date;
    _startDate = null;
    _endDate = null;
    _rangeAnchorDate = null; // 清除范围选择的锚点
    notifyListeners();
  }

  void handleLongPress(DateTime longPressedDate) {
    // 只有在单选模式下且有已选日期时，才能创建或修改范围
    if (_selectionType == SelectionType.single && _selectedDate != null) {
      // 这是第一次长按，创建一个新的范围
      _rangeAnchorDate = _selectedDate; // 将当前单选日期设为锚点
      _updateRange(longPressedDate);
    } else if (_selectionType == SelectionType.range && _rangeAnchorDate != null) {
      // 范围已存在，修改或取消它
      // 确定当前长按的日期是否是范围的端点之一
      final isStart = DateUtils.isSameDay(longPressedDate, _startDate);
      final isEnd = DateUtils.isSameDay(longPressedDate, _endDate);

      if (isStart || isEnd) {
        // 如果长按的是范围的端点，则取消范围，并恢复到锚点日期的单选状态
        selectDate(_rangeAnchorDate!);
      } else {
        // 如果长按的是新日期，则更新范围
        _updateRange(longPressedDate);
      }
    }
    notifyListeners();
  }

  void _updateRange(DateTime secondDate) {
    _selectionType = SelectionType.range;
    _selectedDate = null; // 清除单选状态
    if (secondDate.isBefore(_rangeAnchorDate!)) {
      _startDate = secondDate;
      _endDate = _rangeAnchorDate;
    } else {
      _startDate = _rangeAnchorDate;
      _endDate = secondDate;
    }
  }
}
