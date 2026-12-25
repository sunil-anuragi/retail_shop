import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/select_customer_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// How the bill is paid. Part of the bill, so nothing has to be opened.
class PaymentWidget extends GetView<BillingViewModel> {
  const PaymentWidget({super.key});

  static final List<TextInputFormatter> _amountFormat = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,8}(\.\d{0,2})?')),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.sectionTitle('Payment'),
          _methods(),
          14.0.h.sizeBoxFromHeight(),
          controller.isSplit.value ? _splitForm() : _singleForm(),
        ],
      ),
    );
  }

  Widget _methods() {
    void select(TenderType? type) {
      controller.paymentError.value = null;
      controller.isSplit.value = type == null;
      if (type != null) controller.method.value = type;
    }

    return Row(
      spacing: 6.w,
      children: [
        for (final TenderType t in TenderType.values)
          _method(
            t.label,
            t.icon,
            !controller.isSplit.value && controller.method.value == t,
            () => select(t),
          ),
        _method(
          'Split',
          Icons.call_split_rounded,
          controller.isSplit.value,
          () => select(null),
        ),
      ],
    );
  }

  Widget _method(String label, IconData icon, bool selected, VoidCallback tap) {
    final Color color = selected ? AppColors.whiteColor : AppColors.textColor;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color:
              selected ? AppColors.primaryColor : AppColors.primaryLightColor,
          borderRadius: BorderRadius.circular(12.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: tap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
              child: Column(
                children: [
                  Icon(
                    icon,
                    size: 24.r,
                    color:
                        selected
                            ? AppColors.whiteColor
                            : AppColors.primaryColor,
                  ),
                  4.0.h.sizeBoxFromHeight(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CustomWidget.text(
                      label,
                      fontSize: AppFontSize.small,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _singleForm() {
    switch (controller.method.value) {
      case TenderType.cash:
        return _cashForm();
      case TenderType.upi:
        return _reference('UPI reference (optional)');
      case TenderType.card:
        return _reference('Last 4 digits or slip number (optional)');
      case TenderType.credit:
        final customer = controller.customer.value;
        if (customer == null) {
          return CustomWidget.customOutlineButton(
            btnText: 'Choose customer',
            icon: Icons.person_add_alt_1_rounded,
            callBack:
                () => CustomWidget.bottomSheet(const SelectCustomerWidget()),
          );
        }
        return CustomWidget.text(
          'The full amount is added to the account of @name.'.trParams({
            'name': customer.name,
          }),
          color: AppColors.mutedTextColor,
        );
    }
  }

  Widget _cashForm() {
    final int? received = controller.cashReceived.value;
    final int change = controller.change;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          children: [
            CustomWidget.filterChip(
              label: 'Exact amount',
              selected: received == null,
              onTap: () => controller.setCashReceived(null),
            ),
            for (final int amount in controller.cashSuggestions)
              CustomWidget.filterChip(
                label: Money.short(amount),
                selected: received == amount,
                onTap: () => controller.setCashReceived(amount),
              ),
          ],
        ),
        8.0.h.sizeBoxFromHeight(),
        CustomWidget.customTextFormField(
          key: const Key('cash_received'),
          controller: controller.cashController,
          labelText: 'Cash received',
          prefixText: '₹ ',
          textInputType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: _amountFormat,
          onChange: (v) => controller.cashReceived.value = Money.parse(v),
        ),
        if (change > 0) ...[
          10.0.h.sizeBoxFromHeight(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: CustomWidget.customBoxDecoration(
              color: AppColors.successBgColor,
              boxBorderColor: AppColors.successBgColor,
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomWidget.text(
                    'Change to return',
                    fontWeight: FontWeight.w600,
                    color: AppColors.successColor,
                  ),
                ),
                CustomWidget.text(
                  Money.format(change),
                  fontSize: AppFontSize.heading,
                  fontWeight: FontWeight.w800,
                  color: AppColors.successColor,
                  tabular: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _reference(String label) => CustomWidget.customTextFormField(
    controller: controller.referenceController,
    labelText: label,
    maxLength: 100,
    textInputAction: TextInputAction.done,
  );

  Widget _splitForm() {
    final int left = controller.totals.finalAmount - controller.splitTotal;
    return Column(
      children: [
        for (final TenderType t in TenderType.values)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: CustomWidget.customTextFormField(
              key: Key('split_${t.name}'),
              controller: controller.splitControllers[t]!,
              labelText: t.label,
              prefixText: '₹ ',
              prefixIcon: Icon(t.icon),
              textInputType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: _amountFormat,
              onChange: (v) => controller.split[t] = Money.parse(v) ?? 0,
            ),
          ),
        CustomWidget.amountRow(
          left < 0 ? 'Too much by' : 'Still to pay',
          Money.format(left.abs()),
          bold: true,
          color: left == 0 ? AppColors.successColor : AppColors.textColor,
        ),
      ],
    );
  }
}

/// Stays below the bill: what is wrong, if anything, and the last step.
class CompleteSaleWidget extends GetView<BillingViewModel> {
  const CompleteSaleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.cart.isEmpty) return const SizedBox.shrink();
      final String? error = controller.paymentError.value;
      return Material(
        color: AppColors.whiteColor,
        child: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderColor)),
            ),
            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null)
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(12.r),
                      decoration: CustomWidget.customBoxDecoration(
                        color: AppColors.dangerBgColor,
                        boxBorderColor: AppColors.dangerBgColor,
                      ),
                      child: CustomWidget.text(
                        error,
                        color: AppColors.dangerColor,
                      ),
                    ),
                  ),
                CustomWidget.customButton(
                  height: 52,
                  color: AppColors.turmericColor,
                  textColor: AppColors.inkColor,
                  btnText: 'Complete sale for @amount'.trParams({
                    'amount': Money.short(controller.totals.finalAmount),
                  }),
                  isLoading: controller.isSaving.value,
                  callBack: controller.completeSale,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
