import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/stock/model/stock_movement_model.dart';
import 'package:retail_shop/screens/drawer/stock/viewModel/stock_movement_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class StockMovementView extends GetView<StockMovementViewModel> {
  static const stockMovementView = '/stockMovementView';

  const StockMovementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: controller.product?.name ?? 'Stock history'),
      body: PagedListWidget<StockMovementData>(
        loader: controller.movements,
        itemBuilder:
            (m) => ListCardWidget(
              title: controller.product == null ? m.productName : m.label,
              subtitle: [
                [
                  if (controller.product == null) m.label,
                  if (m.createdAt != null)
                    showDate('dd MMM yyyy, h:mm a', m.createdAt!),
                  if (m.userName.isNotEmpty) m.userName,
                ].join(', '),
                if (m.reason != null) m.reason!,
              ].join('\n'),
              amount:
                  '${m.quantityMilli > 0 ? '+' : ''}${Quantity.format(m.quantityMilli)}',
              amountColor:
                  m.quantityMilli > 0
                      ? AppColors.successColor
                      : AppColors.textColor,
            ),
        emptyWidget: CustomWidget.messageWidget(
          icon: Icons.history_rounded,
          title: 'No stock changes yet',
        ),
      ),
    );
  }
}
