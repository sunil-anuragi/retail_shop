import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/viewModel/ledger_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

/// Account of the [LedgerParty] passed as argument.
class LedgerView extends GetView<LedgerViewModel> {
  static const ledgerView = '/ledgerView';

  const LedgerView({super.key});

  bool get _isCustomer => controller.party.isCustomer;

  String get _action => _isCustomer ? 'Receive payment' : 'Pay supplier';

  String _owed(int balance) => switch (balance) {
    0 => 'Nothing is owed',
    > 0 => _isCustomer ? 'They owe the shop' : 'The shop owes them',
    _ => _isCustomer ? 'They paid ahead' : 'The shop paid ahead',
  };

  void _pay() {
    final int owed = controller.balance.value ?? 0;
    final TextEditingController amount = TextEditingController(
      text: owed > 0 ? Money.input(owed) : '',
    );
    final TextEditingController reference = TextEditingController();
    final Rx<PaymentMethod> method = PaymentMethod.cash.obs;
    CustomWidget.bottomSheet(
      FormSheet(
        title: _action,
        message: controller.party.name,
        btnText: _action,
        onSave:
            () => controller.pay(
              Money.parse(amount.text)!,
              method.value,
              reference.text.trim(),
            ),
        children: [
          MoneyField(
            key: const Key('payment_amount'),
            controller: amount,
            label: 'Amount',
          ),
          Obx(
            () => ChoiceField.payment(
              selected: method.value,
              onSelected: (v) => method.value = v,
            ),
          ),
          CustomWidget.customTextFormField(
            controller: reference,
            labelText: 'Reference (optional)',
            maxLength: 255,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: controller.party.name),
      body: Column(
        children: [
          Obx(() {
            final int? balance = controller.balance.value;
            if (balance == null) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              padding: EdgeInsets.all(16.r),
              decoration: CustomWidget.customBoxDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomWidget.text(
                    _owed(balance),
                    color: AppColors.mutedTextColor,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CustomWidget.text(
                      Money.format(balance.abs()),
                      fontSize: AppFontSize.amount,
                      fontWeight: FontWeight.w800,
                      tabular: true,
                    ),
                  ),
                  12.0.h.sizeBoxFromHeight(),
                  CustomWidget.customButton(btnText: _action, callBack: _pay),
                ],
              ),
            );
          }),
          Expanded(
            child: PagedListWidget<LedgerEntry>(
              loader: controller.entries,
              itemBuilder:
                  (e) => ListCardWidget(
                    title: e.label,
                    subtitle: [
                      if (e.createdAt != null)
                        showDate('dd MMM yyyy, h:mm a', e.createdAt!),
                      if (e.notes != null) e.notes!,
                    ].join('\n'),
                    amount:
                        '${e.amount < 0 ? '- ' : ''}${Money.format(e.amount.abs())}',
                    amountColor:
                        e.amount < 0
                            ? AppColors.successColor
                            : AppColors.textColor,
                    amountNote: 'Balance @amount'.trParams({
                      'amount': Money.format(e.balanceAfter),
                    }),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.menu_book_rounded,
                title: 'No entries yet',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
