import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/date_filter_widget.dart';
import 'package:retail_shop/commonWidget/figure_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/pending_banner_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/sale_widget.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/money.dart';

class SalesView extends GetView<SalesViewModel> {
  const SalesView({super.key});

  /// A cashier sees the total of the bills in the list, which are their own.
  Widget _totals() {
    final totals = controller.totals.value;
    if (totals != null) {
      final int sold = totals.netSales + totals.refunds;
      return FigureCardWidget(
        title: 'Sales after returns',
        amount: Money.short(totals.netSales),
        caption: DateRanges.show(controller.range.value),
        figures: [
          ('Bills', '${totals.billCount}'),
          (
            'Average bill',
            totals.billCount == 0
                ? '-'
                : Money.short((sold / totals.billCount).round()),
          ),
          ('Returned', Money.short(totals.refunds)),
          ('Profit on goods', Money.short(totals.grossProfit)),
        ],
      );
    }
    final status = controller.sales.status.value;
    if (controller.catalog.isManager || status.data.isEmpty) {
      return const SizedBox.shrink();
    }
    final DaySummary s = DaySummary.fromSales(status.data);
    return FigureCardWidget(
      title:
          controller.sales.hasMore
              ? 'Newest @count bills'.trParams({
                'count': '${status.data.length}',
              })
              : 'Sales',
      amount: Money.short(s.total),
      caption: DateRanges.show(controller.range.value),
      figures: [
        ('Bills', '${s.billCount}'),
        ('Average bill', Money.short(s.averageBill)),
        ('Discounts', Money.short(s.discount)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Sales'),
      body: Column(
        children: [
          const PendingBannerWidget(),
          Obx(
            () => DateFilterWidget(
              range: controller.range.value,
              onSelected: controller.selectRange,
            ),
          ),
          Expanded(
            child: PagedListWidget<SaleData>(
              loader: controller.sales,
              header: Obx(_totals),
              onRefresh: controller.reload,
              itemBuilder:
                  (s) => SaleWidget(
                    sale: s,
                    isProfitShown: true,
                    onTap:
                        () => Get.toNamed(
                          SaleDetailView.saleDetailView,
                          arguments: s,
                        ),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.receipt_long_outlined,
                title: 'No sales found',
                message: 'Choose other dates above, or make a new bill.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
