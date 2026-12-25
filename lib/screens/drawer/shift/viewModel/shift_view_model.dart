import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/drawer/shift/model/shift_model.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/save_controller.dart';
import 'package:retail_shop/util/user_details.dart';

class ShiftViewModel extends SaveController {
  final SyncController sync = Get.find();
  final AuthenticationViewModel _auth = Get.find();
  final UserDetails _userDetails = UserDetails();

  late final PagedLoader<ShiftData> shifts = PagedLoader(
    url: ApiUrl.shifts,
    parse: (json) => parsePage(json, ShiftData.fromJson),
  );

  /// This user's open shift. A manager also sees the shifts of others.
  ShiftData? get current => shifts.status.value.data.firstWhereOrNull(
    (e) => e.isOpen && e.userId == _auth.authModel.value.user?.id,
  );

  @override
  void onInit() {
    super.onInit();
    shifts.reload();
  }

  @override
  void onClose() {
    shifts.dispose();
    super.onClose();
  }

  Future<bool> openShift(int openingCash) async {
    final Map<String, dynamic>? reply = await save(ApiUrl.shifts, {
      'opening_cash': openingCash,
      'counter_code': await _userDetails.getCounterCode,
    });
    if (reply == null) return false;
    // The server answers with the shift that was already open, if any.
    final ShiftData shift = ShiftData.fromJson(reply);
    showSnack(
      msg:
          shift.openingCash == openingCash
              ? 'Shift opened with @amount'.trParams({
                'amount': Money.format(openingCash),
              })
              : 'Your shift was already open with @amount'.trParams({
                'amount': Money.format(shift.openingCash),
              }),
    );
    shifts.reload();
    return true;
  }

  Future<bool> closeShift(
    ShiftData shift,
    int countedCash,
    String notes,
  ) async {
    final Map<String, dynamic>? reply = await save(
      ApiUrl.closeShift(shift.id),
      {'closing_cash': countedCash, if (notes.isNotEmpty) 'notes': notes},
    );
    if (reply == null) return false;
    showSnack(
      msg: 'Shift closed. @difference'.trParams({
        'difference': difference(ShiftData.fromJson(reply).variance).tr,
      }),
    );
    shifts.reload();
    return true;
  }

  static String difference(int? variance) => switch (variance ?? 0) {
    0 => 'Cash matches',
    < 0 => '@amount short'.trParams({'amount': Money.format(-variance!)}),
    _ => '@amount extra'.trParams({'amount': Money.format(variance!)}),
  };
}
