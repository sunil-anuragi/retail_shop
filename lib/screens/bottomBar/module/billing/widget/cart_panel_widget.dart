import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_item_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/discount_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/payment_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/select_customer_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/tax_engine.dart';

/// The whole bill on one screen: items, customer, discount, tax and payment.
class CartPanelWidget extends GetView<BillingViewModel> {
  const CartPanelWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final TaxResult totals = controller.totals;
      final bool isEmpty = controller.cart.isEmpty;
      return ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          if (isEmpty)
            CustomWidget.messageWidget(
              icon: Icons.add_shopping_cart_rounded,
              title: 'The bill is empty',
              message: 'Tap a product or scan a barcode to add it.',
            )
          else ...[
            for (final item in controller.cart) CartItemWidget(item: item),
            14.0.h.sizeBoxFromHeight(),
            _customer(),
            8.0.h.sizeBoxFromHeight(),
            CustomWidget.amountRow('Subtotal', Money.format(totals.subtotal)),
            _discount(totals),
            if (controller.discountPercent.value > 0) _approval(),
            CustomWidget.amountRow(
              controller.catalog.settings.priceMode == 'inclusive'
                  ? 'GST (included in prices)'
                  : 'GST',
              Money.format(totals.totalTax),
              color: AppColors.mutedTextColor,
            ),
            if (totals.roundOff != 0)
              CustomWidget.amountRow(
                'Round off',
                Money.format(totals.roundOff),
                color: AppColors.mutedTextColor,
              ),
            CustomWidget.amountRow(
              'Total',
              Money.format(totals.finalAmount),
              bold: true,
            ),
            const Divider(height: 24),
            const PaymentWidget(),
          ],
        ],
      );
    });
  }

  Widget _customer() {
    final customer = controller.customer.value;
    return Material(
      color: AppColors.primaryLightColor,
      borderRadius: BorderRadius.circular(14.r),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        leading: const Icon(
          Icons.person_outline_rounded,
          color: AppColors.primaryColor,
        ),
        title: CustomWidget.text(
          customer?.name ?? AppString.walkInCustomer,
          fontWeight: FontWeight.w600,
          maxLine: 1,
        ),
        subtitle:
            customer?.phone == null
                ? null
                : CustomWidget.text(
                  customer!.phone!,
                  fontSize: AppFontSize.small,
                  color: AppColors.mutedTextColor,
                ),
        trailing:
            customer == null
                ? CustomWidget.text(
                  'Change',
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                )
                : IconButton(
                  tooltip: 'Remove customer'.tr,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => controller.customer.value = null,
                ),
        onTap: () => CustomWidget.bottomSheet(const SelectCustomerWidget()),
      ),
    );
  }

  Widget _approval() {
    final String? approver = controller.approval.value?.approver;
    if (controller.needsApproval) {
      return Align(
        alignment: Alignment.centerLeft,
        child: CustomWidget.statusChip(
          'Needs a manager PIN. Tap the discount.',
          color: AppColors.pendingColor,
          background: AppColors.pendingBgColor,
        ),
      );
    }
    if (approver == null) return const SizedBox.shrink();
    return CustomWidget.text(
      'Approved by @name'.trParams({'name': approver}),
      fontSize: AppFontSize.small,
      color: AppColors.successColor,
    );
  }

  Widget _discount(TaxResult totals) {
    final double percent = controller.discountPercent.value;
    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: () => CustomWidget.bottomSheet(const DiscountWidget()),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: CustomWidget.text(
                percent == 0
                    ? 'Add discount'
                    : 'Discount @percent%'.trParams({
                      'percent': Quantity.format((percent * 1000).round()),
                    }),
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
            if (percent > 0)
              CustomWidget.text(
                '-${Money.format(totals.discount)}',
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
                tabular: true,
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryColor,
              ),
          ],
        ),
      ),
    );
  }
}
