import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class PaymentView extends GetView<BillingViewModel> {
  static const paymentView = '/paymentView';

  const PaymentView({super.key});

  static final List<TextInputFormatter> _amountFormat = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,8}(\.\d{0,2})?')),
  ];

  @override
  Widget build(BuildContext context) {
    // Fixed when the screen opens, so it does not flash to zero while closing.
    final int total = controller.totals.finalAmount;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Take payment'),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(16.r),
                    children: [
                      _total(total),
                      20.0.h.sizeBoxFromHeight(),
                      Obx(_methods),
                      20.0.h.sizeBoxFromHeight(),
                      Obx(
                        () =>
                            controller.isSplit.value
                                ? _splitForm(total)
                                : _singleForm(total),
                      ),
                    ],
                  ),
                ),
                _footer(total),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _total(int total) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: CustomWidget.customBoxDecoration(
        color: AppColors.inkColor,
        boxBorderColor: AppColors.inkColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.text(
            controller.customer.value?.name ?? AppString.walkInCustomer,
            color: AppColors.inkMutedColor,
            maxLine: 1,
          ),
          4.0.h.sizeBoxFromHeight(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomWidget.text(
              Money.format(total),
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: AppColors.whiteColor,
              tabular: true,
            ),
          ),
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

    return Wrap(
      spacing: 8.w,
      runSpacing: 4.h,
      children: [
        for (final TenderType t in TenderType.values)
          CustomWidget.filterChip(
            label: t.label,
            selected: !controller.isSplit.value && controller.method.value == t,
            onTap: () => select(t),
          ),
        CustomWidget.filterChip(
          label: 'Split',
          selected: controller.isSplit.value,
          onTap: () => select(null),
        ),
      ],
    );
  }

  Widget _singleForm(int total) {
    switch (controller.method.value) {
      case TenderType.cash:
        return _cashForm(total);
      case TenderType.upi:
        return _reference('UPI reference (optional)');
      case TenderType.card:
        return _reference('Last 4 digits or slip number (optional)');
      case TenderType.credit:
        final customer = controller.customer.value;
        return CustomWidget.text(
          customer == null
              ? 'Go back and choose a customer to sell on credit.'
              : 'The full amount is added to the account of ${customer.name}.',
          color: AppColors.mutedTextColor,
        );
    }
  }

  Widget _cashForm(int total) {
    final int change = controller.cashReceived.value - total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomWidget.customTextFormField(
          key: const Key('cash_received'),
          controller: controller.cashController,
          labelText: 'Cash received',
          prefixText: '₹ ',
          textInputType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: _amountFormat,
          onChange: (v) => controller.cashReceived.value = Money.parse(v) ?? 0,
        ),
        8.0.h.sizeBoxFromHeight(),
        Wrap(
          spacing: 8.w,
          children: [
            for (final int amount in controller.cashSuggestions)
              CustomWidget.filterChip(
                label: Money.short(amount),
                selected: controller.cashReceived.value == amount,
                onTap: () => controller.setCashReceived(amount),
              ),
          ],
        ),
        16.0.h.sizeBoxFromHeight(),
        if (change > 0)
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
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.successColor,
                  tabular: true,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reference(String label) => CustomWidget.customTextFormField(
    controller: controller.referenceController,
    labelText: label,
    maxLength: 100,
    textInputAction: TextInputAction.done,
  );

  Widget _splitForm(int total) {
    final int left = total - controller.splitTotal;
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

  Widget _footer(int total) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      child: Column(
        children: [
          Obx(() {
            final String? error = controller.paymentError.value;
            if (error == null) return const SizedBox.shrink();
            return Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(12.r),
                decoration: CustomWidget.customBoxDecoration(
                  color: AppColors.dangerBgColor,
                  boxBorderColor: AppColors.dangerBgColor,
                ),
                child: CustomWidget.text(error, color: AppColors.dangerColor),
              ),
            );
          }),
          Obx(
            () => CustomWidget.customButton(
              height: 54,
              btnText: 'Complete sale for ${Money.short(total)}',
              isLoading: controller.isSaving.value,
              callBack: controller.completeSale,
            ),
          ),
        ],
      ),
    );
  }
}
