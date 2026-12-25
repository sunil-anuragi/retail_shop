import 'dart:convert';

import 'package:get/get.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:uuid/uuid.dart';

/// Base for screens that post money or stock.
///
/// When the reply is lost, the server may already have saved the entry. The
/// same entry sent again carries the same key, so it is not posted twice. A
/// changed entry is a new one and gets a new key.
class SaveController extends BaseController {
  static const String noAnswer =
      'No answer from the server. Press the button again without changing '
      'anything. It will not be saved twice.';

  final RxBool isSaving = false.obs;
  String? _entry;
  String _key = '';

  /// The server's reply, or null when it was not saved. The reason is shown.
  Future<Map<String, dynamic>?> save(
    String url,
    Map<String, dynamic> params, {
    bool isUpdate = false,
  }) async {
    if (isSaving.value) return null;
    removeUnFocusManager();
    isSaving.value = true;
    final String entry = '$url ${jsonEncode(params)}';
    if (entry != _entry) {
      _entry = entry;
      _key = const Uuid().v4();
    }
    Map<String, dynamic>? reply;
    await (isUpdate ? apiService.putRequest : _post)(
      url: url,
      params: params,
      header: {'Idempotency-Key': _key},
      onSuccess: (data) {
        reply = data['response'];
        _entry = null;
      },
      onError: (msg) => showError(msg: msg),
      onNetworkError: () => showError(msg: noAnswer),
    );
    isSaving.value = false;
    return reply;
  }

  Future<void> _post({
    required String url,
    Map<String, dynamic>? params,
    Map<String, dynamic>? header,
    required ApiSuccess onSuccess,
    required ApiError onError,
    ApiNetworkError? onNetworkError,
  }) => apiService.postRequest(
    url: url,
    params: params,
    header: header,
    onSuccess: onSuccess,
    onError: onError,
    onNetworkError: onNetworkError,
  );
}
