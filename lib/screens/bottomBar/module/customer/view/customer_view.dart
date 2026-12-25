import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/add_customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/viewModel/customer_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/widget/customer_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/view/ledger_view.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class CustomerView extends GetView<CustomerViewModel> {
  static const customerView = '/customerView';

  const CustomerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Customers',
        actions: [
          IconButton(
            tooltip: 'Add customer'.tr,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () => Get.toNamed(AddCustomerView.addCustomerView),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: Obx(
              () => CustomWidget.customTextFormField(
                controller: controller.searchController,
                hintText: 'Search by name, phone or GSTIN',
                textInputAction: TextInputAction.search,
                onChange: (v) => controller.search.value = v,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon:
                    controller.search.value.isEmpty
                        ? null
                        : IconButton(
                          tooltip: 'Clear search'.tr,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: controller.clearSearch,
                        ),
              ),
            ),
          ),
          Expanded(
            child: PagedListWidget<CustomerData>(
              loader: controller.customers,
              itemBuilder:
                  (c) => CustomerWidget(
                    customer: c,
                    onTap:
                        () => CustomWidget.bottomSheet(
                          _CustomerDetail(customer: c),
                        ),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.person_search_rounded,
                title: 'No customers found',
                btnText: 'Add customer',
                callBack: () => Get.toNamed(AddCustomerView.addCustomerView),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerDetail extends StatelessWidget {
  final CustomerData customer;

  const _CustomerDetail({required this.customer});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            customer.name,
            fontSize: AppFontSize.title,
            fontWeight: FontWeight.w700,
          ),
          if (customer.address != null) ...[
            4.0.h.sizeBoxFromHeight(),
            CustomWidget.text(
              customer.address!,
              color: AppColors.mutedTextColor,
            ),
          ],
          const Divider(height: 28),
          CustomWidget.amountRow('Phone', customer.phone ?? 'None'),
          CustomWidget.amountRow('GSTIN', customer.gstin ?? 'None'),
          CustomWidget.amountRow(
            'Credit limit',
            customer.creditLimit == null
                ? 'No limit'
                : Money.format(customer.creditLimit!),
          ),
          18.0.h.sizeBoxFromHeight(),
          CustomWidget.customOutlineButton(
            btnText: 'Account and payments',
            icon: Icons.menu_book_rounded,
            callBack: () {
              Get.back();
              Get.toNamed(
                LedgerView.ledgerView,
                arguments: LedgerParty(
                  ApiUrl.customers,
                  customer.id,
                  customer.name,
                ),
              );
            },
          ),
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.customButton(
            btnText: 'Bill this customer',
            icon: Icons.point_of_sale_rounded,
            callBack: () {
              Get.until((route) => route.isFirst);
              Get.find<BillingViewModel>().customer.value = customer;
              Get.find<BottomBarViewModel>().changeTab(
                BottomBarViewModel.billing,
              );
            },
          ),
        ],
      ),
    );
  }
}
