# Omni Calendar View

OmniCalendarView is a powerful, highly customizable, and performant calendar view component designed for Flutter. It seamlessly integrates single date selection, date range selection, and Lunar calendar display, all managed through an intuitive Controller pattern that makes state management and external interaction simpler than ever.

## ✨ Preview

## Core Features
- 🚀 State-View Separation: Utilizes a ChangeNotifier controller pattern, where the UI (OmniCalendarView) is responsible for rendering, and the logic and state (OmniCalendarController) are responsible for management. This results in a clean, maintainable, and extensible code structure.
- 📅 Flexible Date Selection:
  - Single Selection: Simply tap on any date to select it. 
  - Range Selection: Long-press on a selected date to initiate range selection mode, then drag to another date to create a range. Long-press an endpoint of the range again to cancel the range selection.
- 🏮 Full Lunar Calendar Support: (Available in Chinese locale only)
  - Displays lunar dates, traditional Chinese festivals (e.g., Spring Festival, Mid-Autumn Festival), and the 24 Solar Terms.
  - Supports one-tap toggling between Gregorian/Lunar hybrid display with smooth animations.
- 🌐 Internationalization (i18n): Built-in support for Chinese and English, easily extendable to other languages.
- 🎨 Highly Customizable: Customize the calendar's behavior and appearance through a rich set of parameters and callbacks.
- 🔄 Fluent User Experience:
  - Smooth month-to-month swiping implemented with PageView.
  - The calendar automatically animates to the target month when a date from a non-visible month is selected.
  - UI element transitions (like height changes) are animated smoothly with AnimatedContainer. 
- ⚡️ Performance Optimized:
  - Month views are built using PageView.builder, rendering only visible pages.
  - UI updates are driven by AnimatedBuilder for localized refreshes, avoiding unnecessary setState calls and ensuring application performance.
## Design Philosophy
> The core design philosophy of OmniCalendarView is "Separation of Concerns".

Centralized State (OmniCalendarController): Instead of placing all state (like the currently displayed month, selected date/range, lunar visibility, etc.) within the State object of a StatefulWidget, I created a separate OmniCalendarController that extends ChangeNotifier. This controller acts as the "brain" and "single source of truth" for the calendar. Any state change is accomplished by calling methods on the controller (e.g., selectDate, jumpToDate).
Reactive UI (OmniCalendarView & AnimatedBuilder): The calendar view itself (OmniCalendarView and its sub-components) is "declarative." It listens to the controller's changes via AnimatedBuilder. When the controller calls notifyListeners(), only the AnimatedBuilder widgets listening to it are rebuilt, updating the UI in the most efficient way possible. This pattern avoids calling setState() on top-level widgets, which would cause unnecessary rebuilds of the entire component tree.
Composition Over Inheritance: The entire calendar is composed of smaller, focused widgets:
CalendarHeader: Displays the year/month, lunar toggle, and current selection.
WeekdayRow: Displays the weekday headers.
CalendarGrid: Responsible for rendering the grid for a single month.
_buildDayCell: Renders a single day cell. It uses a clever Stack to layer the range background, selection background, and text content, enabling complex visual effects.
Intuitive Interaction Design: I believe a long-press is a fitting gesture to transition from "single selection" mode to "range selection" mode, as it doesn't conflict with the standard tap event. The logic within the handleLongPress method cleanly manages the creation, modification, and cancellation of ranges, providing a fluid user experience.

## Getting Started
### Installation
Add this to your package's pubspec.yaml file:
```yaml
dependencies:
omni_calendar_view: ^1.0.0 
```
然后运行 `flutter pub get`。

### Basic Usage
```dart
import 'package:flutter/material.dart';
import 'package:omni_calendar_view/omni_calendar_view.dart';

class MyCalendarPage extends StatefulWidget {
  const MyCalendarPage({super.key});

  @override
  State<MyCalendarPage> createState() => _MyCalendarPageState();
}

class _MyCalendarPageState extends State<MyCalendarPage> {
  // 1. 创建控制器
  late final OmniCalendarController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OmniCalendarController(initialDate: DateTime.now());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Omni Calendar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: OmniCalendarView(
          controller: _controller,
          showLunar: true, 
          locale: const Locale('en', 'EN'), 
          onDateSelected: (date) {
            print(' $date');
          },
          onDateRangeSelected: (dateRange) {
            print(' ${dateRange.start} - ${dateRange.end}');
          },
          onMonthChanged: (newMonth) {
            print('$newMonth');
          },
        ),
      ),
    );
  }
}
```

###  外部控制
You can control the calendar's state externally via the OmniCalendarController.

```dart
// Jump to the month of a specific date
_controller.jumpToDate(DateTime(2025, 10, 1));

// Programmatically select a date
_controller.selectDate(DateTime(2025, 7, 26));

// Toggle lunar display (this will also be overridden by OmniCalendarView's showLunar property)
_controller.toggleLunar(false);

```


## API Overview
### OmniCalendarView

| Property                | Type                         | Description                                 |
| ------------------- | ---------------------------- | ------------------------------------ |
| controller          | OmniCalendarController       | Required. The controller for state management.        |
| showSurroundingDays | bool                         | Whether to show dates from the previous/next month. Defaults to true. |
| showLunar           | bool                         | Whether to show the lunar calendar. Defaults to false.         |
| locale              | Locale                       | The locale, supports zh and en. Defaults to zh. |
| onHeaderTap         | VoidCallback?                | Callback when the top year/month header is tapped.            |
| onDateSelected      | ValueChanged<DateTime>?      | Callback when a single date is tapped.               |
| onDateRangeSelected | ValueChanged<DateTimeRange>? | Callback when a date range is selected.            |
| onMonthChanged      | ValueChanged<DateTime>?      | Callback when the month changes due to swiping.        |

### OmniCalendarController

| 属性/方法            | 类型           | 描述                                        |
| -------------------- | -------------- | ------------------------------------------- |
| displayedDate        | DateTime       | (Getter) The currently displayed month.                   |
| selectedDate         | DateTime?      | (Getter) The currently selected single date.              |
| selectedDateRange    | DateTimeRange? | (Getter) The currently selected date range.              |
| showLunar            | bool           | (Getter) The current visibility of the lunar calendar.                |
| selectionType        | SelectionType  | (Getter) The current selection mode (single or range). |
| jumpToDate(DateTime) | void           | Jumps to the month view of the specified date.          |
| selectDate(DateTime) | void           | Programmatically selects a date.                      |
| toggleLunar(bool)    | void           | Toggles the lunar display.                              |


