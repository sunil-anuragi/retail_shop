import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/viewModel/customer_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class AddCustomerView extends StatefulWidget {
  static const addCustomerView = '/addCustomerView';

  const AddCustomerView({super.key});

  @override
  State<AddCustomerView> createState() => _AddCustomerViewState();
}

class _AddCustomerViewState extends State<AddCustomerView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final CustomerViewModel controller = Get.find();

  @override
  void initState() {
    super.initState();
    controller.clearForm();
  }

  String? _validateGstin(String? v) {
    final String text = (v ?? '').trim();
    if (text.isEmpty) return null;
    return RegExp(r'^\d{2}[A-Za-z0-9]{13}$').hasMatch(text)
        ? null
        : 'A GSTIN has 15 characters and starts with the 2-digit state code';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add customer'),
      body: Form(
        key: _formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.all(20.r),
              children: [
                CustomWidget.customTextFormField(
                  key: const Key('customer_name'),
                  controller: controller.nameController,
                  labelText: 'Name',
                  maxLength: 255,
                  textCapitalization: TextCapitalization.words,
                  validator:
                      (v) =>
                          (v ?? '').trim().isEmpty
                              ? 'Enter the customer name'
                              : null,
                ),
                16.0.h.sizeBoxFromHeight(),
                CustomWidget.customTextFormField(
                  controller: controller.phoneController,
                  labelText: 'Phone (optional)',
                  maxLength: 20,
                  textInputType: TextInputType.phone,
                ),
                16.0.h.sizeBoxFromHeight(),
                CustomWidget.customTextFormField(
                  key: const Key('customer_gstin'),
                  controller: controller.gstinController,
                  labelText: 'GSTIN (optional)',
                  maxLength: 15,
                  textCapitalization: TextCapitalization.characters,
                  validator: _validateGstin,
                ),
                16.0.h.sizeBoxFromHeight(),
                CustomWidget.customTextFormField(
                  controller: controller.creditLimitController,
                  labelText: 'Credit limit (optional)',
                  helperText:
                      'Leave empty if this customer cannot buy on credit',
                  prefixText: '₹ ',
                  textInputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  validator:
                      (v) =>
                          (v ?? '').isEmpty || Money.parse(v!) != null
                              ? null
                              : 'Enter a valid amount',
                ),
                16.0.h.sizeBoxFromHeight(),
                CustomWidget.customTextFormField(
                  controller: controller.addressController,
                  labelText: 'Address (optional)',
                  maxLines: 3,
                  textInputType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                ),
                24.0.h.sizeBoxFromHeight(),
                Obx(
                  () => CustomWidget.customButton(
                    btnText: 'Add customer',
                    isLoading: controller.isSaving.value,
                    callBack: () {
                      if (_formKey.currentState!.validate()) {
                        controller.addCustomer();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
