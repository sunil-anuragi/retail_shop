import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// What to do with a code. Answers with a line to show, or null if refused.
typedef OnScan = Future<String?> Function(String code);

/// Returns the first code it reads through `Get.back(result: code)`. Given an
/// [OnScan] as argument it stays open instead, to scan one item after another.
class BarcodeScannerView extends StatefulWidget {
  static const barcodeScannerView = '/barcodeScannerView';

  const BarcodeScannerView({super.key});

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  final OnScan? _onScan = Get.arguments is OnScan ? Get.arguments : null;
  final RepeatFilter _filter = RepeatFilter();
  bool _isBusy = false;
  String? _added;

  Future<void> _onDetect(BarcodeCapture capture) async {
    final String? code = capture.barcodes.firstOrNull?.rawValue;
    if (_isBusy || code == null || code.isEmpty) return;
    final OnScan? onScan = _onScan;
    if (onScan == null) {
      _isBusy = true;
      Get.back(result: code);
      return;
    }
    if (!_filter.accept(code, DateTime.now())) return;
    _isBusy = true;
    try {
      final String? added = await onScan(code);
      if (added != null) HapticFeedback.mediumImpact();
      if (mounted) setState(() => _added = added);
    } finally {
      _isBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _onScan == null ? 'Scan barcode' : 'Scan items',
      ),
      body: Column(
        children: [Expanded(child: _camera()), if (_onScan != null) _footer()],
      ),
    );
  }

  Widget _camera() {
    return MobileScanner(
      onDetect: _onDetect,
      errorBuilder:
          (context, error) => CustomWidget.messageWidget(
            icon: Icons.no_photography_outlined,
            title: 'Camera is not available',
            message:
                error.errorCode == MobileScannerErrorCode.permissionDenied
                    ? 'Allow camera access in the device settings, or type the barcode in the search box.'
                    : 'Type the barcode in the search box instead.',
            btnText: 'Go back',
            callBack: () => Get.back(),
          ),
    );
  }

  Widget _footer() {
    return ColoredBox(
      color: AppColors.inkColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: CustomWidget.text(
                    _added ?? 'Point the camera at a barcode',
                    fontWeight: FontWeight.w600,
                    color: AppColors.whiteColor,
                    maxLine: 2,
                  ),
                ),
              ),
              12.0.w.sizeBoxFromWidth(),
              CustomWidget.customButton(
                width: 110,
                color: AppColors.turmericColor,
                textColor: AppColors.inkColor,
                btnText: 'Done',
                callBack: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The camera reads the same pack many times a second. It counts again only
/// after it has been out of view for a moment.
class RepeatFilter {
  static const Duration gap = Duration(milliseconds: 1200);
  String? _code;
  DateTime? _seenAt;

  bool accept(String code, DateTime now) {
    final bool isRepeat = code == _code && now.difference(_seenAt!) < gap;
    _code = code;
    _seenAt = now;
    return !isRepeat;
  }
}
