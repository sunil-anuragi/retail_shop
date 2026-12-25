import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';

/// Returns the first code it reads through `Get.back(result: code)`.
class BarcodeScannerView extends StatefulWidget {
  static const barcodeScannerView = '/barcodeScannerView';

  const BarcodeScannerView({super.key});

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  bool _isDone = false;

  void _onDetect(BarcodeCapture capture) {
    final String? code = capture.barcodes.firstOrNull?.rawValue;
    if (_isDone || code == null || code.isEmpty) return;
    _isDone = true;
    Get.back(result: code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Scan barcode'),
      body: MobileScanner(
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
      ),
    );
  }
}
