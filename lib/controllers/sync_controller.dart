import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/sync_status_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/logger.dart';
import 'package:retail_shop/util/user_details.dart';

enum _SendResult { sent, refused, noConnection }

/// Bills made without a connection, and sending them once it is back.
class SyncController extends BaseController {
  final AuthenticationViewModel _auth = Get.find();
  final UserDetails _userDetails = UserDetails();

  final RxList<PendingSale> pending = <PendingSale>[].obs;
  final RxBool isOnline = true.obs;
  final RxBool isSyncing = false.obs;

  /// Goes up whenever the server has new sales, so open lists can reload.
  final RxInt salesChanged = 0.obs;
  final Rx<ApiStatus<SyncStatusModel>> serverStatus =
      ApiStatus(data: SyncStatusModel()).obs;
  StreamSubscription<List<ConnectivityResult>>? _connection;

  int get waitingCount => pending.where((e) => e.error == null).length;
  int get refusedCount => pending.where((e) => e.error != null).length;

  /// Resolves once saved bills are in memory; nothing may write before that.
  late final Future<void> ready = _loadSaved();

  @override
  void onInit() {
    super.onInit();
    ready;
    _connection = Connectivity().onConnectivityChanged.listen(
      (result) {
        isOnline.value = !result.contains(ConnectivityResult.none);
        if (isOnline.value) flush();
      },
      onError: (e) => logger('Connection state not available: $e'),
    );
  }

  @override
  void onClose() {
    _connection?.cancel();
    super.onClose();
  }

  Future<void> _loadSaved() async {
    pending.value = parseList(
      await _userDetails.getPendingSales,
      PendingSale.fromJson,
    );
  }

  Future<void> _save() => _userDetails.savePendingSales(
    pending.map((e) => e.toJson()).toList(),
  );

  Future<void> addPending(PendingSale sale) async {
    await ready;
    pending.add(sale);
    await _save();
  }

  Future<void> discard(PendingSale sale) async {
    pending.remove(sale);
    await _save();
  }

  /// Sends waiting bills oldest first and returns how many went through.
  /// Refused bills are only tried again when [retryRefused] is set.
  Future<int> flush({bool retryRefused = false}) async {
    await ready;
    final int? shopId = _auth.authModel.value.shop?.id;
    if (isSyncing.value || _auth.authModel.value.accessToken == null) return 0;
    isSyncing.value = true;
    int sent = 0;
    try {
      final List<PendingSale> batch =
          pending
              .where(
                (e) =>
                    e.shopId == shopId && (retryRefused || e.error == null),
              )
              .toList();
      for (final PendingSale sale in batch) {
        final _SendResult result = await _send(sale);
        if (result == _SendResult.noConnection) break;
        if (result == _SendResult.sent) {
          pending.remove(sale);
          sent++;
        }
        pending.refresh();
        await _save();
      }
    } finally {
      isSyncing.value = false;
      if (sent > 0) salesChanged.value++;
    }
    return sent;
  }

  /// `sync/sales` drops bill discounts and answers 500 when it refuses a bill,
  /// so discounted bills go to `sales`, and a failure there is asked again on
  /// `sales` to learn the reason. The shared transaction id makes that safe.
  /// Bills go one at a time so a refused one cannot hold back the rest.
  Future<_SendResult> _send(PendingSale sale) async {
    if (sale.discountPercent == 0) {
      final _SendResult result = await _sendToSync(sale);
      if (result != _SendResult.refused) return result;
    }
    return _sendToSales(sale);
  }

  Future<_SendResult> _sendToSync(PendingSale sale) async {
    _SendResult result = _SendResult.noConnection;
    await apiService.postRequest(
      url: ApiUrl.syncSales,
      params: {
        'device_identifier': 'POS-COUNTER-${sale.counterCode}',
        'sales': [sale.toSyncApi()],
      },
      onSuccess: (data) {
        final String? status = data['response']['results'][0]['status'];
        result =
            status == 'created' || status == 'duplicate'
                ? _SendResult.sent
                : _SendResult.refused;
      },
      onError: (_) => result = _SendResult.refused,
      onNetworkError: () {},
    );
    return result;
  }

  Future<_SendResult> _sendToSales(PendingSale sale) async {
    _SendResult result = _SendResult.noConnection;
    await apiService.postRequest(
      url: ApiUrl.sales,
      params: sale.toSaleApi(),
      header: {'Idempotency-Key': sale.clientTxnId},
      onSuccess: (_) => result = _SendResult.sent,
      onError: (msg) {
        sale.error = msg;
        result = _SendResult.refused;
      },
      onNetworkError: () {},
    );
    return result;
  }

  /// API calling for recent sync batches on the server
  Future<void> getServerStatus() async {
    serverStatus.value.apiStatusType = ApiStatusType.loading;
    serverStatus.refresh();
    await apiService.getRequest(
      url: ApiUrl.syncStatus,
      onSuccess: (data) {
        serverStatus.value = ApiStatus(
          data: SyncStatusModel.fromJson(data['response']),
        );
      },
      onError: (msg) {
        serverStatus.value.apiStatusType = ApiStatusType.error;
        serverStatus.value.errorMsg = msg;
      },
    );
    serverStatus.refresh();
  }

  /// API calling for server health
  Future<bool> checkServer() async {
    bool ok = false;
    await apiService.getRequest(
      url: ApiUrl.health,
      onSuccess: (data) => ok = data['response']['status'] == 'ok',
      onError: (_) {},
    );
    return ok;
  }
}
