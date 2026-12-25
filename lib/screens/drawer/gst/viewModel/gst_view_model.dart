import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/shop_summary_loader.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/drawer/gst/model/gst_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:share_plus/share_plus.dart';

class GstViewModel extends BaseController {
  final CatalogController catalog = Get.find();

  /// Whole months: that is how the server adds up GST.
  final Rx<DateTimeRange> range = DateRanges.monthPresets.values.first.obs;
  final Rx<ApiStatus<GstSummary>> summary = ApiStatus(data: GstSummary()).obs;

  /// The file being made: `b2b`, `hsn` or `credit_notes`. Null when none is.
  final RxnString exporting = RxnString();

  /// Files are made for one month at a time, as they are filed.
  bool get isOneMonth => range.value.months.length == 1;

  static String _month(DateTime m) => DateFormat('yyyy-MM').format(m);

  @override
  void onInit() {
    super.onInit();
    getSummary();
  }

  void selectRange(DateTimeRange value) {
    range.value = DateRanges.wholeMonths(value);
    getSummary();
  }

  Future<void> getSummary() async {
    final DateTimeRange asked = range.value;
    summary.value = ApiStatus(
      data: GstSummary(),
      apiStatusType: ApiStatusType.loading,
    );
    String? error;
    final List<GstSummary> months = await loadFew(asked.months, (m) async {
      GstSummary result = GstSummary();
      await apiService.getRequest(
        url: ApiUrl.gstSummary,
        query: {'month': _month(m)},
        onSuccess: (data) => result = GstSummary.fromJson(data['response']),
        onError: (msg) => error = msg,
      );
      return result;
    });
    // Ignore a slow answer for dates no longer chosen.
    if (asked != range.value) return;
    // Without one of its months the total would be wrong.
    summary.value =
        error == null
            ? ApiStatus(data: GstSummary.ofMonths(months))
            : ApiStatus(
              data: GstSummary(),
              apiStatusType: ApiStatusType.error,
              errorMsg: error,
            );
  }

  /// API calling for the accountant's file, then the share sheet
  Future<void> export(String type) async {
    if (exporting.value != null) return;
    exporting.value = type;
    String? name;
    String csv = '';
    await apiService.getRequest(
      url: ApiUrl.gstExport,
      query: {'month': _month(range.value.start), 'type': type},
      onSuccess: (data) {
        name = '${data['response']['filename']}';
        csv = '${data['response']['csv']}';
      },
      onError: (msg) => showError(msg: msg),
    );
    if (name != null) {
      try {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              // Excel needs the mark at the start to read names in Hindi.
              XFile.fromData(
                utf8.encode('\uFEFF$csv'),
                mimeType: 'text/csv',
                name: name,
              ),
            ],
            fileNameOverrides: [name!],
          ),
        );
      } catch (e) {
        showError(msg: 'The file could not be shared. Try again.');
      }
    }
    exporting.value = null;
  }
}
