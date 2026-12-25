import 'package:flutter/material.dart';
import 'package:retail_shop/screens/drawer/summary/model/shop_summary_model.dart';
import 'package:retail_shop/util/date_ranges.dart';

/// One bar of the profit and loss graph.
class ProfitPeriod {
  final DateTimeRange range;
  final ShopSummary summary;

  /// Date patterns of the two lines under the bar.
  final (String, String) labels;

  const ProfitPeriod(this.range, this.summary, this.labels);

  int get profit => summary.profitAfterExpenses;

  /// Days, weeks, months or years, so a graph has 14 bars or a few more. One
  /// day alone says nothing, so it is shown with the six days before it.
  static List<(DateTimeRange, (String, String))> split(DateTimeRange range) {
    DateTime day(DateTime d, int add) => DateTime(d.year, d.month, d.day + add);
    final DateTimeRange r =
        range.isOneDay
            ? DateTimeRange(start: day(range.end, -6), end: range.end)
            : range;
    final int days = r.days;
    final (DateTime Function(DateTime) next, (String, String) labels) =
        days <= 14
            ? ((d) => day(d, 1), ('d', 'MMM'))
            : days <= 98
            ? ((d) => day(d, 7), ('d', 'MMM'))
            : days <= 731
            ? ((d) => DateTime(d.year, d.month + 1), ('MMM', 'yy'))
            : ((d) => DateTime(d.year + 1), ('yyyy', ' '));
    final List<(DateTimeRange, (String, String))> parts = [];
    for (DateTime d = r.start; !d.isAfter(r.end); d = next(d)) {
      final DateTime last = day(next(d), -1);
      parts.add((
        DateTimeRange(start: d, end: last.isAfter(r.end) ? r.end : last),
        labels,
      ));
    }
    return parts;
  }
}
