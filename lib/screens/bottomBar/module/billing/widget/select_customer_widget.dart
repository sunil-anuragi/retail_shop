import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/add_customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/widget/customer_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

class SelectCustomerWidget extends StatefulWidget {
  const SelectCustomerWidget({super.key});

  @override
  State<SelectCustomerWidget> createState() => _SelectCustomerWidgetState();
}

class _SelectCustomerWidgetState extends State<SelectCustomerWidget> {
  final BillingViewModel controller = Get.find();
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(CustomerData? customer) {
    controller.customer.value = customer;
    Navigator.pop(context);
  }

  Future<void> _add() async {
    Navigator.pop(context);
    final dynamic customer = await Get.toNamed(AddCustomerView.addCustomerView);
    if (customer is CustomerData) controller.customer.value = customer;
  }

  @override
  Widget build(BuildContext context) {
    final List<CustomerData> customers = controller.catalog.searchCustomers(
      _search.text,
    );
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.65,
      child: Column(
        children: [
          8.0.h.sizeBoxFromHeight(),
          CustomWidget.sectionTitle(
            'Choose customer',
            trailing: TextButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: CustomWidget.text(
                'New',
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          CustomWidget.customTextFormField(
            controller: _search,
            hintText: 'Search by name, phone or GSTIN',
            textInputAction: TextInputAction.search,
            prefixIcon: const Icon(Icons.search_rounded),
            onChange: (_) => setState(() {}),
          ),
          Expanded(
            child:
                customers.isEmpty
                    ? CustomWidget.messageWidget(
                      icon: Icons.person_search_rounded,
                      title: 'No customers found',
                      btnText: 'Add customer',
                      callBack: _add,
                    )
                    : ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      itemCount: customers.length,
                      separatorBuilder: (_, __) => 8.0.h.sizeBoxFromHeight(),
                      itemBuilder:
                          (_, i) => CustomerWidget(
                            customer: customers[i],
                            onTap: () => _select(customers[i]),
                          ),
                    ),
          ),
        ],
      ),
    );
  }
}
