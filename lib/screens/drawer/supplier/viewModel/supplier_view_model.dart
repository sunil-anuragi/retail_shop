import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';
import 'package:retail_shop/util/save_controller.dart';

class SupplierViewModel extends SaveController with ListSearch {
  late final PagedLoader<SupplierData> suppliers = PagedLoader(
    url: ApiUrl.suppliers,
    query: () => searchQuery,
    parse: (json) => parsePage(json, SupplierData.fromJson),
  );

  @override
  void onInit() {
    super.onInit();
    suppliers.reload();
    reloadOnSearch(suppliers);
  }

  @override
  void onClose() {
    suppliers.dispose();
    super.onClose();
  }

  /// API calling for add a supplier, or change [id]; closes the form with it
  Future<void> saveSupplier(int? id, Map<String, dynamic> params) async {
    final reply = await save(
      id == null ? ApiUrl.suppliers : ApiUrl.supplier(id),
      params,
      isUpdate: id != null,
    );
    if (reply == null) return;
    closeScreen(SupplierData.fromJson(reply));
    showSnack(msg: id == null ? 'Supplier added' : 'Supplier saved');
    suppliers.reload();
  }
}
