import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/pending_banner_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/sale_widget.dart';

class SalesView extends GetView<SalesViewModel> {
  const SalesView({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: controller.date.value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (day != null) controller.selectDate(day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Sales',
        isShowDrawer: true,
        actions: [
          IconButton(
            tooltip: 'Choose a date',
            icon: const Icon(Icons.calendar_today_rounded),
            onPressed: () => _pickDate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const PendingBannerWidget(),
          Obx(() {
            final DateTime? day = controller.date.value;
            if (day == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: CustomWidget.text(
                    DateFormat('dd MMM yyyy').format(day),
                    fontWeight: FontWeight.w600,
                  ),
                  deleteButtonTooltipMessage: 'Show all dates',
                  onPressed: () => _pickDate(context),
                  onDeleted: () => controller.selectDate(null),
                ),
              ),
            );
          }),
          Expanded(
            child: PagedListWidget<SaleData>(
              loader: controller.sales,
              itemBuilder:
                  (s) => SaleWidget(
                    sale: s,
                    onTap:
                        () => Get.toNamed(
                          SaleDetailView.saleDetailView,
                          arguments: s,
                        ),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.receipt_long_outlined,
                title: 'No sales found',
                message: 'Bills appear here as soon as they are paid.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
