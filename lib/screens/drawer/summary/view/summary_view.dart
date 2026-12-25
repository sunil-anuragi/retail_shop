import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/date_filter_widget.dart';
import 'package:retail_shop/commonWidget/figure_card_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/summary/model/shop_summary_model.dart';
import 'package:retail_shop/screens/drawer/summary/viewModel/summary_view_model.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/screens/drawer/summary/widget/profit_chart_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/money.dart';

class SummaryView extends GetView<SummaryViewModel> {
  static const summaryView = '/summaryView';

  const SummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Sales and profit'),
      body: Column(
        children: [
          Obx(
            () => DateFilterWidget(
              range: controller.range.value,
              onSelected: controller.selectRange,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.getSummary,
              child: Obx(
                () => ApiStatusManageWidget<ShopSummary>(
                  apiStatus: controller.summary.value,
                  loadingWidget: CustomWidget.listShimmer(),
                  onRetry: controller.getSummary,
                  child: _report(controller.summary.value.data),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _graph() {
    final status = controller.graph.value;
    if (status.isError) {
      return Row(
        children: [
          Expanded(
            child: CustomWidget.text(
              'The graph could not be loaded.',
              color: AppColors.mutedTextColor,
            ),
          ),
          TextButton(
            onPressed: controller.getGraph,
            child: CustomWidget.text(
              'Try again',
              fontWeight: FontWeight.w700,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      );
    }
    if (status.data.isEmpty) {
      return SizedBox(
        height: 130,
        child: Center(child: CustomWidget.customLoader()),
      );
    }
    return ProfitChartWidget(periods: status.data);
  }

  Widget _report(ShopSummary s) {
    final int profit = s.profitAfterExpenses;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.r),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigureCardWidget(
                  title:
                      profit < 0
                          ? 'Loss after expenses'
                          : 'Profit after expenses',
                  icon:
                      profit < 0
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                  amount: Money.short(profit.abs()),
                  caption: DateRanges.show(controller.range.value),
                  figures: [
                    ('Sales', Money.short(s.netSales)),
                    ('Bills', '${s.billCount}'),
                    ('Expenses', Money.short(s.expenses)),
                  ],
                ),
                12.0.h.sizeBoxFromHeight(),
                CustomWidget.section(
                  children: [
                    CustomWidget.sectionTitle('Profit and loss'),
                    Obx(_graph),
                  ],
                ),
                20.0.h.sizeBoxFromHeight(),
                CustomWidget.sectionTitle('Sales'),
                CustomWidget.amountRow(
                  'Before discount',
                  Money.format(s.grossSales),
                ),
                CustomWidget.amountRow('Discounts', Money.format(s.discount)),
                CustomWidget.amountRow('GST', Money.format(s.gst)),
                CustomWidget.amountRow(
                  'Refunds for returned items',
                  Money.format(s.refunds),
                ),
                CustomWidget.amountRow(
                  'Sales after returns',
                  Money.format(s.netSales),
                  bold: true,
                ),
                const Divider(height: 32),
                CustomWidget.sectionTitle('Profit'),
                CustomWidget.amountRow(
                  'Sales without GST',
                  Money.format(s.taxable),
                ),
                CustomWidget.amountRow(
                  'Cost of goods sold',
                  Money.format(s.costOfGoods),
                ),
                CustomWidget.amountRow(
                  'Profit on goods',
                  Money.format(s.grossProfit),
                  bold: true,
                ),
                CustomWidget.amountRow('Expenses', Money.format(s.expenses)),
                CustomWidget.amountRow(
                  'Profit after expenses',
                  Money.format(s.profitAfterExpenses),
                  bold: true,
                  color:
                      s.profitAfterExpenses < 0
                          ? AppColors.dangerColor
                          : AppColors.successColor,
                ),
                const Divider(height: 32),
                CustomWidget.amountRow(
                  'Stock in the shop now, at cost',
                  Money.format(s.stockValue),
                ),
                if (s.topProducts.isNotEmpty) ...[
                  const Divider(height: 32),
                  CustomWidget.sectionTitle('Best sellers'),
                  for (final (name, quantity, amount) in s.topProducts)
                    CustomWidget.amountRow(
                      '$name (${Quantity.format(quantity)})',
                      Money.format(amount),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
