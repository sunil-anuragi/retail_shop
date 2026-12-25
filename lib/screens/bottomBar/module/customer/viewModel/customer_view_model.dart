import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/money.dart';

class CustomerViewModel extends BaseController {
  final CatalogController catalog = Get.find();
  final TextEditingController searchController = TextEditingController();
  final RxString search = ''.obs;

  late final PagedLoader<CustomerData> customers = PagedLoader(
    url: ApiUrl.customers,
    query:
        () => {
          if (search.value.trim().isNotEmpty) 'search': search.value.trim(),
        },
    parse: (json) {
      final CustomerModel model = CustomerModel.fromJson(json);
      return (data: model.data, lastPage: model.lastPage, total: model.total);
    },
    offlineData: () => catalog.searchCustomers(search.value),
  );

  /// Add customer form
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController gstinController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController creditLimitController = TextEditingController();
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    customers.reload();
    debounce(
      search,
      (_) => customers.reload(),
      time: const Duration(milliseconds: 350),
    );
  }

  @override
  void onClose() {
    customers.dispose();
    super.onClose();
  }

  void clearSearch() {
    searchController.clear();
    search.value = '';
  }

  void clearForm() {
    for (final TextEditingController c in [
      nameController,
      phoneController,
      gstinController,
      addressController,
      creditLimitController,
    ]) {
      c.clear();
    }
  }

  /// API calling for create a customer; closes the form with the new customer
  Future<void> addCustomer() async {
    if (isSaving.value) return;
    removeUnFocusManager();
    isSaving.value = true;
    final String gstin = gstinController.text.trim().toUpperCase();
    final String shopState = catalog.shop?.stateCode ?? '24';
    await apiService.postRequest(
      url: ApiUrl.customers,
      params: {
        'name': nameController.text.trim(),
        if (phoneController.text.trim().isNotEmpty)
          'phone': phoneController.text.trim(),
        if (gstin.isNotEmpty) 'gstin': gstin,
        if (addressController.text.trim().isNotEmpty)
          'address': addressController.text.trim(),
        'credit_limit': Money.parse(creditLimitController.text) ?? 0,
        // The first two digits of a GSTIN are the state.
        'state_code': gstin.isEmpty ? shopState : gstin.substring(0, 2),
      },
      onSuccess: (data) {
        final CustomerData customer = CustomerData.fromJson(data['response']);
        catalog.addCustomer(customer);
        customers.reload();
        Get.back(result: customer);
        showSnack(msg: 'Customer added');
      },
      onError: (msg) => showError(msg: msg),
    );
    isSaving.value = false;
  }
}
