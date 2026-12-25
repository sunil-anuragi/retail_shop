import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/money.dart';

/// One row of the GST report: a rate, an HSN code, a bill, or the total.
class GstRow {
  String name;
  String? detail;
  int taxable;
  int cgst;
  int sgst;
  int igst;
  int amount;

  GstRow({
    this.name = '',
    this.detail,
    this.taxable = 0,
    this.cgst = 0,
    this.sgst = 0,
    this.igst = 0,
    this.amount = 0,
  });

  int get tax => cgst + sgst + igst;

  GstRow operator +(GstRow o) => GstRow(
    name: name,
    detail: detail,
    taxable: taxable + o.taxable,
    cgst: cgst + o.cgst,
    sgst: sgst + o.sgst,
    igst: igst + o.igst,
    amount: amount + o.amount,
  );

  factory GstRow.fromJson(
    Map<String, dynamic> json, {
    String name = '',
    String? detail,
  }) => GstRow(
    name: name,
    detail: detail,
    taxable: parseInt(json['taxable_amount']) ?? 0,
    cgst: parseInt(json['cgst_amount']) ?? 0,
    sgst: parseInt(json['sgst_amount']) ?? 0,
    igst: parseInt(json['igst_amount']) ?? 0,
    amount: parseInt(json['final_amount'] ?? json['total_amount']) ?? 0,
  );
}

/// `GET gst/summary` for one month, or several months added up.
class GstSummary {
  GstRow totals;
  List<GstRow> rates;
  List<GstRow> hsn;
  List<GstRow> b2b;

  /// Null from a server that does not take returns off the totals yet.
  List<GstRow>? creditNotes;
  int b2cCount;
  int b2cAmount;

  GstSummary({
    GstRow? totals,
    this.rates = const [],
    this.hsn = const [],
    this.b2b = const [],
    this.creditNotes,
    this.b2cCount = 0,
    this.b2cAmount = 0,
  }) : totals = totals ?? GstRow();

  factory GstSummary.ofMonths(List<GstSummary> months) {
    List<GstRow> merged(List<GstRow> Function(GstSummary) rows) {
      final Map<String, GstRow> byName = {};
      for (final GstRow r in months.expand(rows)) {
        byName.update(r.name, (e) => e + r, ifAbsent: () => r);
      }
      return byName.values.toList();
    }

    return GstSummary(
      totals: months.fold<GstRow>(GstRow(), (sum, m) => sum + m.totals),
      rates: merged((m) => m.rates),
      hsn: merged((m) => m.hsn),
      b2b: [for (final m in months) ...m.b2b],
      creditNotes:
          months.any((m) => m.creditNotes == null)
              ? null
              : [for (final m in months) ...m.creditNotes!],
      b2cCount: months.fold(0, (sum, m) => sum + m.b2cCount),
      b2cAmount: months.fold(0, (sum, m) => sum + m.b2cAmount),
    );
  }

  factory GstSummary.fromJson(Map<String, dynamic> json) => GstSummary(
    totals: GstRow.fromJson(Map<String, dynamic>.from(json['totals'] as Map)),
    rates: parseList(
      json['rates'],
      (e) => GstRow.fromJson(
        e,
        name: '${Quantity.format(parseMilli(e['rate']))}%',
      ),
    ),
    hsn: parseList(
      json['hsn'],
      (e) => GstRow.fromJson(
        e,
        name: '${e['hsn'] ?? ''}',
        detail: parseText(e['description']),
      ),
    ),
    b2b: parseList(
      json['b2b'],
      (e) => GstRow.fromJson(
        e,
        name: '${e['customer_name'] ?? ''}',
        detail:
            '${e['invoice_number']}, ${e['business_date']}\n${e['customer_gstin']}',
      ),
    ),
    creditNotes:
        json['credit_notes'] == null
            ? null
            : parseList(
              json['credit_notes'],
              (e) => GstRow.fromJson(
                e,
                name: '${e['customer_name'] ?? ''}',
                detail:
                    '${e['credit_note_number']}, ${e['credit_note_date']}\n'
                    '${e['invoice_number']}',
              ),
            ),
    b2cCount: parseInt(json['b2c_count']) ?? 0,
    b2cAmount: parseInt(json['b2c_amount']) ?? 0,
  );
}
