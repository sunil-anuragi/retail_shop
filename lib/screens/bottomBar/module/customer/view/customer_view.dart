import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/add_customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/viewModel/customer_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/widget/customer_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class CustomerView extends GetView<CustomerViewModel> {
  const CustomerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Customers',
        isShowDrawer: true,
        actions: [
          IconButton(
            tooltip: 'Add customer',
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
                          tooltip: 'Clear search',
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
            fontSize: 18,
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
          // The API has no current balance, only the one the account began with.
          CustomWidget.amountRow(
            'Opening balance',
            Money.format(customer.openingBalance),
          ),
          18.0.h.sizeBoxFromHeight(),
          CustomWidget.customButton(
            btnText: 'Bill this customer',
            icon: Icons.point_of_sale_rounded,
            callBack: () {
              Get.back();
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
