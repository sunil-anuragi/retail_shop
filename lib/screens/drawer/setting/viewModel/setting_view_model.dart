import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/util/save_controller.dart';

typedef ShopProfile = ({ShopData shop, ShopSettings settings});

/// Shop details and billing rules. The manager reads them, the owner saves.
class SettingViewModel extends SaveController {
  final CatalogController catalog = Get.find();

  /// Null until loaded.
  final Rx<ApiStatus<ShopProfile?>> profile =
      ApiStatus<ShopProfile?>(data: null).obs;

  @override
  void onInit() {
    super.onInit();
    getSettings();
  }

  ShopProfile _parse(Map<String, dynamic> json) => (
    shop: ShopData.fromJson(json['shop']),
    settings: ShopSettings(
      json['settings'] is Map
          ? Map<String, dynamic>.from(json['settings'])
          : {},
    ),
  );

  Future<void> getSettings() async {
    profile.value = ApiStatus(data: null, apiStatusType: ApiStatusType.loading);
    await apiService.getRequest(
      url: ApiUrl.settings,
      onSuccess:
          (data) => profile.value = ApiStatus(data: _parse(data['response'])),
      onError:
          (msg) =>
              profile.value = ApiStatus(
                data: null,
                apiStatusType: ApiStatusType.error,
                errorMsg: msg,
              ),
    );
  }

  Future<void> saveSettings(Map<String, dynamic> params) async {
    final reply = await save(ApiUrl.settings, params, isUpdate: true);
    if (reply == null) return;
    closeScreen();
    showSnack(msg: 'Settings saved');
    // Billing uses these at once on this counter.
    catalog.refreshReference();
  }
}
