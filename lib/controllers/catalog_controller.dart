import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/enum/user_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/logger.dart';
import 'package:retail_shop/util/user_details.dart';

/// The shop's products, customers and settings, kept on the device so billing
/// is instant and works without a connection.
class CatalogController extends BaseController {
  final AuthenticationViewModel _auth = Get.find();
  final UserDetails _userDetails = UserDetails();

  final Rx<ApiStatus<ReferenceModel>> reference =
      ApiStatus(data: ReferenceModel()).obs;

  List<ProductData> get products => reference.value.data.products;
  List<CategoryData> get categories => reference.value.data.categories;
  List<UnitData> get units => reference.value.data.units;
  List<TaxCategoryData> get taxCategories => reference.value.data.taxCategories;
  List<CustomerData> get customers => reference.value.data.customers;
  ShopSettings get settings => reference.value.data.settings;
  ShopData? get shop => reference.value.data.shop ?? _auth.authModel.value.shop;
  UserType get role => _auth.authModel.value.user?.userType ?? UserType.cashier;
  bool get isOwner => role == UserType.owner;

  /// Manager or owner: may see costs and change shop records.
  bool get isManager => role != UserType.cashier;
  bool get hasData => reference.value.data.syncedAt != null;

  List<ProductData> get lowStock =>
      products.where((e) => e.isLowStock).toList()
        ..sort((a, b) => a.stockMilli.compareTo(b.stockMilli));

  /// Largest bill discount the server accepts from this user.
  double get discountLimit => switch (role) {
    UserType.owner => 100,
    UserType.manager => settings.managerDiscountLimit,
    UserType.cashier => settings.cashierDiscountLimit,
  };

  /// Shows the saved copy at once, then refreshes it from the server.
  Future<void> load() async {
    if (!hasData) {
      try {
        final Map<String, dynamic>? saved = await _userDetails.getReference;
        if (saved != null) {
          reference.value = ApiStatus(data: ReferenceModel.fromJson(saved));
        }
      } catch (e) {
        logger('Saved catalogue could not be read: $e');
      }
    }
    await refreshReference();
  }

  /// API calling for the product, customer and settings bundle
  Future<void> refreshReference() async {
    reference.value.apiStatusType = ApiStatusType.loading;
    reference.refresh();
    await apiService.getRequest(
      url: ApiUrl.syncReference,
      onSuccess: (data) async {
        final Map<String, dynamic> json = data['response'];
        reference.value = ApiStatus(data: ReferenceModel.fromJson(json));
        try {
          await _userDetails.saveReference(json);
        } catch (e) {
          logger('Catalogue not saved for offline use: $e');
        }
      },
      onError: (msg) {
        reference.value.apiStatusType = ApiStatusType.error;
        reference.value.errorMsg = msg;
      },
    );
    // A 401 calls neither callback.
    if (reference.value.isLoading) {
      reference.value.apiStatusType = ApiStatusType.none;
    }
    reference.refresh();
  }

  void clear() => reference.value = ApiStatus(data: ReferenceModel());

  ProductData? productById(int id) => reference.value.data.productsById[id];

  ProductData? findByCode(String code) {
    final String c = code.trim().toLowerCase();
    return c.isEmpty ? null : reference.value.data.productsByCode[c];
  }

  List<ProductData> search(String query, {int? categoryId}) {
    final List<String> words = query.trim().toLowerCase().split(RegExp(r'\s+'));
    return products.where((e) {
      if (categoryId != null && e.categoryId != categoryId) return false;
      return words.every(e.searchText.contains);
    }).toList();
  }

  List<CustomerData> searchCustomers(String query) {
    final String q = query.trim().toLowerCase();
    return customers
        .where(
          (e) => '${e.name} ${e.phone ?? ''} ${e.gstin ?? ''}'
              .toLowerCase()
              .contains(q),
        )
        .toList();
  }

  void addCustomer(CustomerData customer) {
    reference.value.data.customers = [customer, ...customers];
    reference.refresh();
  }

  /// Keeps stock right on this counter until the next refresh.
  void reduceStock(List<CartItem> items) {
    for (final CartItem item in items) {
      productById(item.productId)?.stockMilli -= item.quantityMilli;
    }
    reference.refresh();
  }
}
