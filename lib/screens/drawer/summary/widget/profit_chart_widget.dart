import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/summary/model/profit_period.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

/// Profit after expenses of each period: bars go up for a profit and down for
/// a loss. A tap on a bar shows its amounts.
class ProfitChartWidget extends StatefulWidget {
  final List<ProfitPeriod> periods;

  const ProfitChartWidget({super.key, required this.periods});

  @override
  State<ProfitChartWidget> createState() => _ProfitChartWidgetState();
}

class _ProfitChartWidgetState extends State<ProfitChartWidget> {
  static const double _height = 130;

  /// Null for the last one.
  int? _selected;

  int get _index => _selected ?? widget.periods.length - 1;

  @override
  void didUpdateWidget(ProfitChartWidget old) {
    super.didUpdateWidget(old);
    if (old.periods != widget.periods) _selected = null;
  }

  static String _result(int profit) =>
      (profit < 0 ? 'Loss @amount' : 'Profit @amount').trParams({
        'amount': Money.short(profit.abs()),
      });

  @override
  Widget build(BuildContext context) {
    final List<ProfitPeriod> periods = widget.periods;
    int top = 0;
    int bottom = 0;
    for (final ProfitPeriod p in periods) {
      top = math.max(top, p.profit);
      bottom = math.max(bottom, -p.profit);
    }
    final int span = math.max(1, top + bottom);
    final double above = top + bottom == 0 ? _height : _height * top / span;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 14.w,
          children: [
            _legend(AppColors.chartProfitColor, 'Profit'),
            _legend(AppColors.chartLossColor, 'Loss'),
          ],
        ),
        10.0.h.sizeBoxFromHeight(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < periods.length; i++)
              Expanded(child: _bar(i, periods[i], span, above)),
          ],
        ),
        10.0.h.sizeBoxFromHeight(),
        _detail(periods[_index]),
      ],
    );
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 5),
      CustomWidget.text(
        label,
        fontSize: AppFontSize.small,
        color: AppColors.mutedTextColor,
      ),
    ],
  );

  Widget _bar(int index, ProfitPeriod p, int span, double above) {
    final bool isLoss = p.profit < 0;
    // Even a very small amount can be seen.
    final double size =
        p.profit == 0 ? 0 : math.max(2, _height * p.profit.abs() / span);
    final Widget bar = FractionallySizedBox(
      widthFactor: 0.7,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 24),
        height: size,
        decoration: BoxDecoration(
          color: isLoss ? AppColors.chartLossColor : AppColors.chartProfitColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(isLoss ? 0 : 4),
            bottom: Radius.circular(isLoss ? 4 : 0),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: index == _index,
      label: '${DateRanges.show(p.range)}: ${_result(p.profit)}',
      excludeSemantics: true,
      onTap: () => setState(() => _selected = index),
      child: GestureDetector(
        key: Key('profit_bar_$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selected = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: index == _index ? AppColors.primaryLightColor : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              SizedBox(
                height: above + 2,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: isLoss ? null : bar,
                ),
              ),
              Container(height: 1, color: AppColors.mutedTextColor),
              SizedBox(
                height: _height - above + 2,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: isLoss ? bar : null,
                ),
              ),
              const SizedBox(height: 4),
              _label(showDate(p.labels.$1, p.range.start)),
              _label(showDate(p.labels.$2, p.range.start)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => SizedBox(
    height: 15,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: CustomWidget.text(
        text,
        fontSize: AppFontSize.caption,
        color: AppColors.mutedTextColor,
      ),
    ),
  );

  Widget _detail(ProfitPeriod p) => Container(
    key: const Key('profit_detail'),
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
    decoration: BoxDecoration(
      color: AppColors.primaryLightColor,
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomWidget.text(
          DateRanges.show(p.range),
          fontSize: AppFontSize.small,
          color: AppColors.mutedTextColor,
        ),
        CustomWidget.text(_result(p.profit), fontWeight: FontWeight.w700),
        CustomWidget.text(
          'Sales @sales, expenses @expenses'.trParams({
            'sales': Money.short(p.summary.netSales),
            'expenses': Money.short(p.summary.expenses),
          }),
          fontSize: AppFontSize.small,
          color: AppColors.mutedTextColor,
        ),
      ],
    ),
  );
}
