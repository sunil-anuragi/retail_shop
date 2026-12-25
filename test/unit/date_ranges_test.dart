import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/screens/drawer/summary/model/profit_period.dart';
import 'package:retail_shop/util/date_ranges.dart';

DateTimeRange range(DateTime a, DateTime b) => DateTimeRange(start: a, end: b);

void main() {
  test('the parts of a graph cover the range without gaps', () {
    for (final (DateTime from, DateTime to, int bars) in [
      (DateTime(2026, 12, 19), DateTime(2026, 12, 25), 7),
      (DateTime(2026, 12), DateTime(2026, 12, 25), 4),
      (DateTime(2026, 4), DateTime(2027, 3, 31), 12),
      (DateTime(2022), DateTime(2026, 12, 25), 5),
    ]) {
      final parts = ProfitPeriod.split(range(from, to));
      expect(parts, hasLength(bars));
      expect(parts.first.$1.start, from);
      expect(parts.last.$1.end, to);
      for (int i = 1; i < parts.length; i++) {
        final DateTime last = parts[i - 1].$1.end;
        expect(
          parts[i].$1.start,
          DateTime(last.year, last.month, last.day + 1),
        );
      }
    }
  });

  test('one day is shown with the six days before it', () {
    final DateTime day = DateTime(2026, 3, 2);
    final parts = ProfitPeriod.split(range(day, day));
    expect(parts, hasLength(7));
    expect(parts.first.$1.start, DateTime(2026, 2, 24));
    expect(parts.last.$1, range(day, day));
  });

  test('GST choices are whole months', () {
    for (final DateTimeRange r in DateRanges.monthPresets.values) {
      expect(DateRanges.wholeMonths(r), r);
    }
    expect(DateRanges.monthPresets['Last quarter']!.months, hasLength(3));
    expect(DateRanges.monthPresets['This financial year']!.start.month, 4);
    expect(DateRanges.today.isOneDay, isTrue);
    expect(DateRanges.presets['Last 7 days']!.days, 7);
  });
}
