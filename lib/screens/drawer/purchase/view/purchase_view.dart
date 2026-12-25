import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/purchase/model/purchase_model.dart';
import 'package:retail_shop/screens/drawer/purchase/view/add_purchase_view.dart';
import 'package:retail_shop/screens/drawer/purchase/viewModel/purchase_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class PurchaseView extends GetView<PurchaseViewModel> {
  static const purchaseView = '/purchaseView';

  const PurchaseView({super.key});

  static String _date(DateTime? d) =>
      d == null ? '' : showDate('dd MMM yyyy', d);

  void _add() => Get.toNamed(AddPurchaseView.addPurchaseView);

  Future<void> _detail(PurchaseData row) async {
    final PurchaseData? p = await controller.getPurchase(row.id);
    if (p == null) return;
    CustomWidget.bottomSheet(
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.0.h.sizeBoxFromHeight(),
            CustomWidget.sectionTitle(p.supplierName),
            CustomWidget.text(
              'Bill @number, @date'.trParams({
                'number': p.invoiceNumber,
                'date': _date(p.invoiceDate),
              }),
              color: AppColors.mutedTextColor,
            ),
            const Divider(height: 28),
            for (final PurchaseItemData i in p.items)
              CustomWidget.amountRow(
                '${i.productName}\n${Quantity.format(i.quantityMilli)} x '
                '${Money.format(i.unitCost)} + '
                '${Quantity.format((i.taxRate * 1000).round())}% GST',
                Money.format(i.totalAmount),
              ),
            const Divider(height: 28),
            CustomWidget.amountRow('Before GST', Money.format(p.subtotal)),
            CustomWidget.amountRow('GST', Money.format(p.taxAmount)),
            CustomWidget.amountRow(
              'Total',
              Money.format(p.totalAmount),
              bold: true,
            ),
            CustomWidget.amountRow(
              'Paid by @method'.trParams({'method': p.method.label.tr}),
              Money.format(p.paidAmount),
            ),
            if (p.dueAmount > 0)
              CustomWidget.amountRow(
                'Added to what the shop owes',
                Money.format(p.dueAmount),
                color: AppColors.pendingColor,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Purchases',
        actions: [
          IconButton(
            tooltip: 'Add purchase'.tr,
            icon: const Icon(Icons.add_rounded),
            onPressed: _add,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchFieldWidget(
            controller: controller,
            hintText: 'Search by supplier or bill number',
          ),
          Expanded(
            child: PagedListWidget<PurchaseData>(
              loader: controller.purchases,
              itemBuilder:
                  (p) => ListCardWidget(
                    title: p.supplierName,
                    subtitle: 'Bill @number, @date'.trParams({
                      'number': p.invoiceNumber,
                      'date': _date(p.invoiceDate),
                    }),
                    amount: Money.format(p.totalAmount),
                    amountNote:
                        p.dueAmount > 0
                            ? '@amount on credit'.trParams({
                              'amount': Money.short(p.dueAmount),
                            })
                            : 'paid',
                    onTap: () => _detail(p),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.inventory_2_outlined,
                title: 'No purchases found',
                btnText: 'Add purchase',
                callBack: _add,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
