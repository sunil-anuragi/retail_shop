import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/screens/drawer/audit/model/audit_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/json_parse.dart';

class AuditViewModel extends BaseController with ListSearch {
  late final PagedLoader<AuditData> logs = PagedLoader(
    url: ApiUrl.audit,
    query: () => searchQuery,
    parse: (json) => parsePage(json, AuditData.fromJson),
  );
  final RxBool isVerifying = false.obs;

  @override
  void onInit() {
    super.onInit();
    logs.reload();
    reloadOnSearch(logs);
  }

  @override
  void onClose() {
    logs.dispose();
    super.onClose();
  }

  /// API calling for check that no entry was removed or put in later
  Future<({bool isValid, String message})?> verify() async {
    if (isVerifying.value) return null;
    isVerifying.value = true;
    ({bool isValid, String message})? result;
    await apiService.getRequest(
      url: ApiUrl.auditVerify,
      onSuccess: (data) {
        final Map<String, dynamic> json = data['response'];
        final bool isValid = json['valid'] == true;
        result = (
          isValid: isValid,
          message:
              isValid
                  ? 'All @count entries follow on from each other. None is missing.'
                      .trParams({
                        'count': '${parseInt(json['logs_verified']) ?? 0}',
                      })
                  : 'The log breaks at entry @number. An entry before it was removed or changed.'
                      .trParams({'number': '${json['broken_at_id']}'}),
        );
      },
      onError: (msg) => showError(msg: msg),
    );
    isVerifying.value = false;
    return result;
  }
}
