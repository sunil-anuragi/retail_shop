import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/view/ledger_view.dart';
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_form_view.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';
import 'package:retail_shop/util/money.dart';

class SupplierView extends GetView<SupplierViewModel> {
  static const supplierView = '/supplierView';

  const SupplierView({super.key});

  Future<void> _ledger(SupplierData s) async {
    await Get.toNamed(
      LedgerView.ledgerView,
      arguments: LedgerParty(ApiUrl.suppliers, s.id, s.name),
    );
    // A payment there changes the balance shown here.
    controller.suppliers.reload();
  }

  void _add() => Get.toNamed(SupplierFormView.supplierFormView);

  void _detail(SupplierData s) => CustomWidget.bottomSheet(
    SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const SizedBox(height: 4),
          CustomWidget.sectionTitle(s.name),
          CustomWidget.amountRow('Phone', s.phone ?? 'None'),
          CustomWidget.amountRow('GSTIN', s.gstin ?? 'None'),
          if (s.address != null) CustomWidget.text(s.address!),
          CustomWidget.customButton(
            btnText: 'Account and payments',
            icon: Icons.menu_book_rounded,
            callBack: () {
              Get.back();
              _ledger(s);
            },
          ),
          CustomWidget.customOutlineButton(
            btnText: 'Edit supplier',
            icon: Icons.edit_outlined,
            callBack: () {
              Get.back();
              Get.toNamed(SupplierFormView.supplierFormView, arguments: s);
            },
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Suppliers',
        actions: [
          IconButton(
            tooltip: 'Add supplier'.tr,
            icon: const Icon(Icons.add_rounded),
            onPressed: _add,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchFieldWidget(
            controller: controller,
            hintText: 'Search by name, phone or GSTIN',
          ),
          Expanded(
            child: PagedListWidget<SupplierData>(
              loader: controller.suppliers,
              itemBuilder:
                  (s) => ListCardWidget(
                    title: s.name,
                    subtitle: s.phone ?? 'No phone number',
                    amount: Money.short(s.balance.abs()),
                    amountNote:
                        s.balance > 0
                            ? 'to pay'
                            : s.balance < 0
                            ? 'paid ahead'
                            : 'settled',
                    onTap: () => _detail(s),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.local_shipping_outlined,
                title: 'No suppliers found',
                btnText: 'Add supplier',
                callBack: _add,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
