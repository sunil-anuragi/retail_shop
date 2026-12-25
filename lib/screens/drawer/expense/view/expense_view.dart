import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/date_filter_widget.dart';
import 'package:retail_shop/commonWidget/figure_card_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/expense/model/expense_model.dart';
import 'package:retail_shop/screens/drawer/expense/view/add_expense_view.dart';
import 'package:retail_shop/screens/drawer/expense/viewModel/expense_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class ExpenseView extends GetView<ExpenseViewModel> {
  static const expenseView = '/expenseView';

  const ExpenseView({super.key});

  void _cancel(ExpenseData e) => askReason(
    title: 'Cancel this expense?',
    message:
        '@name, @amount. It stays in the list, but no longer counts in the totals.'
            .trParams({
              'name': e.category.tr,
              'amount': Money.format(e.amount),
            }),
    btnText: 'Cancel expense',
    onSave: (reason) => controller.cancel(e, reason),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Expenses',
        actions: [
          IconButton(
            tooltip: 'Add expense'.tr,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.toNamed(AddExpenseView.addExpenseView),
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(
            () => DateFilterWidget(
              range: controller.range.value,
              onSelected: controller.selectRange,
            ),
          ),
          SearchFieldWidget(
            controller: controller,
            hintText: 'Search by category or note',
          ),
          Expanded(
            child: PagedListWidget<ExpenseData>(
              loader: controller.expenses,
              header: Obx(_totals),
              onRefresh: controller.reload,
              itemBuilder: _row,
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.receipt_outlined,
                title: 'No expenses found',
                btnText: 'Add expense',
                callBack: () => Get.toNamed(AddExpenseView.addExpenseView),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totals() {
    String amount(int? paise) => paise == null ? '-' : Money.short(paise);
    return FigureCardWidget(
      title: 'Expenses',
      amount: amount(controller.totalRange.value),
      caption: DateRanges.show(controller.range.value),
      figures: [
        ('Today', amount(controller.totalToday.value)),
        ('This month', amount(controller.totalMonth.value)),
      ],
    );
  }

  Widget _row(ExpenseData e) => ListCardWidget(
    title: e.category,
    subtitle: [
      if (e.date != null) showDate('dd MMM yyyy', e.date!),
      e.method.label,
      if (e.notes != null) e.notes!,
      if (e.cancelReason != null)
        'Cancelled: @reason'.trParams({'reason': '${e.cancelReason}'}),
    ].join(', '),
    amount: Money.format(e.amount),
    amountColor: e.isCancelled ? AppColors.mutedTextColor : AppColors.textColor,
    chip:
        e.isCancelled
            ? CustomWidget.statusChip(
              'Cancelled',
              color: AppColors.dangerColor,
              background: AppColors.dangerBgColor,
            )
            : null,
    onTap: e.isCancelled ? null : () => _cancel(e),
  );
}
