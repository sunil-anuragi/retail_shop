import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/util/show_date.dart';

/// Ranges of whole days. Both ends are included.
class DateRanges {
  static DateTime get _today => DateUtils.dateOnly(DateTime.now());

  static DateTimeRange get today => DateTimeRange(start: _today, end: _today);

  static DateTimeRange get thisMonth =>
      DateTimeRange(start: DateTime(_today.year, _today.month), end: _today);

  /// Ready-made choices of the date filter.
  static Map<String, DateTimeRange> get presets {
    final DateTime t = _today;
    final DateTime yesterday = DateTime(t.year, t.month, t.day - 1);
    return {
      'Today': today,
      'Yesterday': DateTimeRange(start: yesterday, end: yesterday),
      'Last 7 days': DateTimeRange(
        start: DateTime(t.year, t.month, t.day - 6),
        end: t,
      ),
      'This month': thisMonth,
      'Last month': _months(t.year, t.month - 1, 1),
    };
  }

  /// Choices for GST, which the server adds up by whole months.
  static Map<String, DateTimeRange> get monthPresets {
    final DateTime t = _today;
    final int quarter = t.month - (t.month - 1) % 3;
    final DateTime yearStart = DateTime(t.month < 4 ? t.year - 1 : t.year, 4);
    return {
      'This month': _months(t.year, t.month, 1),
      'Last month': _months(t.year, t.month - 1, 1),
      'This quarter': _months(t.year, quarter, t.month - quarter + 1),
      'Last quarter': _months(t.year, quarter - 3, 3),
      'This financial year': DateTimeRange(
        start: yearStart,
        end: DateTime(t.year, t.month + 1, 0),
      ),
    };
  }

  static DateTimeRange _months(int year, int month, int count) => DateTimeRange(
    start: DateTime(year, month),
    end: DateTime(year, month + count, 0),
  );

  static DateTimeRange wholeMonths(DateTimeRange r) => DateTimeRange(
    start: DateTime(r.start.year, r.start.month),
    end: DateTime(r.end.year, r.end.month + 1, 0),
  );

  static String show(DateTimeRange r) =>
      r.isOneDay
          ? showDate('dd MMM yyyy', r.start)
          : '@start to @end'.trParams({
            'start': showDate('dd MMM yyyy', r.start),
            'end': showDate('dd MMM yyyy', r.end),
          });
}

extension DayRange on DateTimeRange {
  bool get isOneDay => start == end;

  int get days => (end.difference(start).inHours / 24).round() + 1;

  /// A day that is not known is not left out.
  bool holds(DateTime? day) =>
      day == null || !day.isBefore(start) && !day.isAfter(end);

  /// First day of every month in the range.
  List<DateTime> get months => [
    for (
      DateTime m = DateTime(start.year, start.month);
      !m.isAfter(end);
      m = DateTime(m.year, m.month + 1)
    )
      m,
  ];
}
