import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/util/tax_engine.dart';

void main() {
  // Produced by the backend's own TaxEngineService on random carts.
  test('gives the same paise as the backend engine', () {
    final List<dynamic> vectors = jsonDecode(
      File('test/fixtures/tax_vectors.json').readAsStringSync(),
    );
    expect(vectors, hasLength(400));
    for (final (int i, dynamic v) in vectors.indexed) {
      final List<TaxLine> lines = [
        for (final dynamic e in v['items'])
          TaxLine(
            quantityMilli: e[0],
            unitPrice: e[1],
            taxRate: (e[2] as num).toDouble(),
          ),
      ];
      final TaxResult r = TaxEngine.calculate(
        items: lines,
        billDiscount: TaxEngine.percentOf(
          TaxEngine.subtotal(lines),
          (v['percent'] as num).toDouble(),
        ),
        gstScheme: v['scheme'],
        priceMode: v['mode'],
        placeOfSupply: v['pos'],
        roundOffEnabled: v['round_off'],
      );
      expect(
        {
          'subtotal': r.subtotal,
          'discount_amount': r.discount,
          'taxable_amount': r.taxable,
          'cgst_amount': r.cgst,
          'sgst_amount': r.sgst,
          'igst_amount': r.igst,
          'round_off': r.roundOff,
          'final_amount': r.finalAmount,
        },
        v['expect'],
        reason: 'vector $i',
      );
      expect(r.lines.fold(0, (s, l) => s + l.discount), r.discount);
    }
  });

  test('an empty bill is zero', () {
    expect(TaxEngine.calculate(items: []).finalAmount, 0);
  });
}
