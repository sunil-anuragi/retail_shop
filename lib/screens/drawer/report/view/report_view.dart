import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/tender_split_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/screens/drawer/report/viewModel/report_view_model.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class ReportView extends GetView<ReportViewModel> {
  static const reportView = '/reportView';

  const ReportView({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: controller.date.value,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (day != null) controller.selectDate(day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Day report',
        actions: [
          Obx(
            () => TextButton.icon(
              onPressed: () => _pickDate(context),
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: CustomWidget.text(
                DateFormat('dd MMM yyyy').format(controller.date.value),
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.getReport,
        child: Obx(
          () => ApiStatusManageWidget<List<SaleData>>(
            apiStatus: controller.sales.value,
            loadingWidget: CustomWidget.listShimmer(),
            onRetry: controller.getReport,
            customNoDataFound: CustomWidget.messageWidget(
              icon: Icons.event_busy_rounded,
              title: 'No sales on this day',
              message: 'Choose another date to see its totals.',
            ),
            child: _report(controller.summary),
          ),
        ),
      ),
    );
  }

  Widget _report(DaySummary s) {
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomWidget.text(
                  Money.format(s.total),
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  tabular: true,
                ),
                CustomWidget.text(
                  '${s.billCount} bills, ${Money.short(s.averageBill)} on average',
                  color: AppColors.mutedTextColor,
                ),
                const Divider(height: 32),
                CustomWidget.sectionTitle('Payments'),
                TenderSplitWidget(summary: s),
                const Divider(height: 32),
                CustomWidget.sectionTitle('Tax'),
                CustomWidget.amountRow(
                  'Taxable value',
                  Money.format(s.taxable),
                ),
                CustomWidget.amountRow('CGST', Money.format(s.cgst)),
                CustomWidget.amountRow('SGST', Money.format(s.sgst)),
                if (s.igst > 0)
                  CustomWidget.amountRow('IGST', Money.format(s.igst)),
                CustomWidget.amountRow(
                  'Discounts given',
                  Money.format(s.discount),
                ),
                const Divider(height: 32),
                CustomWidget.sectionTitle('GST by rate'),
                _slabRow('Rate', 'Taxable', 'GST', isHeader: true),
                for (final GstSlab slab in s.gstSlabs)
                  _slabRow(
                    '${Quantity.format((slab.rate * 1000).round())}%',
                    Money.format(slab.taxable),
                    Money.format(slab.tax),
                  ),
                const Divider(height: 32),
                CustomWidget.sectionTitle('Best sellers'),
                for (final TopItem item in s.topItems.take(10))
                  CustomWidget.amountRow(
                    '${item.name} (${Quantity.format(item.quantityMilli)} ${item.unitCode})',
                    Money.format(item.amount),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _slabRow(String a, String b, String c, {bool isHeader = false}) {
    Widget cell(String text, TextAlign align) => Expanded(
      child: CustomWidget.text(
        text,
        textAlign: align,
        fontWeight: isHeader ? FontWeight.w600 : FontWeight.w400,
        color: isHeader ? AppColors.mutedTextColor : AppColors.textColor,
        tabular: true,
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          cell(a, TextAlign.start),
          cell(b, TextAlign.end),
          cell(c, TextAlign.end),
        ],
      ),
    );
  }
}
