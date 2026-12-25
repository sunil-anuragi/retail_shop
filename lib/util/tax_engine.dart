/// One line given to [TaxEngine.calculate].
class TaxLine {
  final int quantityMilli;
  final int unitPrice;
  final double taxRate;

  const TaxLine({
    required this.quantityMilli,
    required this.unitPrice,
    required this.taxRate,
  });
}

class TaxLineResult {
  final int discount;
  final int taxable;
  final int cgst;
  final int sgst;
  final int igst;
  final int total;

  const TaxLineResult({
    required this.discount,
    required this.taxable,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.total,
  });
}

class TaxResult {
  final List<TaxLineResult> lines;
  final int subtotal;
  final int discount;
  final int taxable;
  final int cgst;
  final int sgst;
  final int igst;
  final int roundOff;
  final int finalAmount;

  const TaxResult({
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.taxable,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.roundOff,
    required this.finalAmount,
  });

  int get totalTax => cgst + sgst + igst;
}

/// Same calculation as the backend `TaxEngineService`.
///
/// The server refuses a sale unless the tenders equal its own total to the
/// paisa, so a change there has to be made here too. Integer arithmetic is used
/// throughout, rounding halves up as PHP's round() does for positive amounts.
class TaxEngine {
  static int _divRound(int a, int b) => (2 * a + b) ~/ (2 * b);

  static int lineAmount(int quantityMilli, int unitPrice) =>
      _divRound(quantityMilli * unitPrice, 1000);

  static int subtotal(List<TaxLine> items) => items.fold(
    0,
    (sum, i) => sum + lineAmount(i.quantityMilli, i.unitPrice),
  );

  static int percentOf(int amount, double percent) =>
      _divRound(amount * (percent * 100).round(), 10000);

  static TaxResult calculate({
    required List<TaxLine> items,
    int billDiscount = 0,
    String gstScheme = 'regular',
    String priceMode = 'inclusive',
    String shopState = '24',
    String placeOfSupply = '24',
    bool roundOffEnabled = true,
  }) {
    final bool isInterState = shopState != placeOfSupply;
    final int rawTotal = subtotal(items);
    int remaining = billDiscount;
    int taxable = 0, cgst = 0, sgst = 0, igst = 0;
    final List<TaxLineResult> lines = [];

    for (int i = 0; i < items.length; i++) {
      final TaxLine item = items[i];
      final int raw = lineAmount(item.quantityMilli, item.unitPrice);

      // The last line takes what is left so the shares add up exactly.
      int discount = 0;
      if (billDiscount > 0 && rawTotal > 0) {
        discount =
            i == items.length - 1
                ? remaining
                : _divRound(raw * billDiscount, rawTotal);
        remaining -= discount;
      }
      final int net = raw - discount < 0 ? 0 : raw - discount;

      int lineTaxable = net, tax = 0;
      final int rate = (item.taxRate * 100).round();
      if (gstScheme == 'regular' && rate > 0) {
        if (priceMode == 'inclusive') {
          lineTaxable = _divRound(net * 10000, 10000 + rate);
          tax = net - lineTaxable;
        } else {
          tax = _divRound(net * rate, 10000);
        }
      }
      final int lineCgst = isInterState ? 0 : _divRound(tax, 2);
      final int lineSgst = isInterState ? 0 : tax - lineCgst;
      final int lineIgst = isInterState ? tax : 0;

      taxable += lineTaxable;
      cgst += lineCgst;
      sgst += lineSgst;
      igst += lineIgst;
      lines.add(
        TaxLineResult(
          discount: discount,
          taxable: lineTaxable,
          cgst: lineCgst,
          sgst: lineSgst,
          igst: lineIgst,
          total: lineTaxable + tax,
        ),
      );
    }

    final int exact = taxable + cgst + sgst + igst;
    final int payable = roundOffEnabled ? _divRound(exact, 100) * 100 : exact;
    return TaxResult(
      lines: lines,
      subtotal: rawTotal,
      discount: billDiscount,
      taxable: taxable,
      cgst: cgst,
      sgst: sgst,
      igst: igst,
      roundOff: payable - exact,
      finalAmount: payable,
    );
  }
}
