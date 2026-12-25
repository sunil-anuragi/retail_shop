import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/services/receipt_service.dart';

import '../helper/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the printed receipt has a letter shape for every character', () async {
    final ReferenceModel reference = ReferenceModel.fromJson(
      fixture('reference'),
    );
    final Map<String, dynamic> json = fixture('sale_show');
    final SaleData sale = SaleData.fromJson(json['sale'] ?? json);
    final List<String> warnings = [];
    late Uint8List bytes;
    // The pdf package prints a warning when the font lacks a character.
    await runZoned(
      () async =>
          bytes = await ReceiptService.buildPdf(
            sale,
            reference.shop,
            reference.settings,
          ),
      zoneSpecification: ZoneSpecification(
        print: (_, __, ___, line) => warnings.add(line),
      ),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(warnings, isEmpty);
    final String? out = Platform.environment['RECEIPT_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });
}
