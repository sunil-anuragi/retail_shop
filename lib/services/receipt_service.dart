import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/money.dart';

typedef ReceiptAction =
    Future<void> Function(SaleData sale, ShopData? shop, ShopSettings settings);

/// Thermal-roll receipt (58 mm or 80 mm, from the shop settings) as a PDF.
class ReceiptService {
  static const String _fontPath =
      'assets/fonts/Plus_Jakarta_Sans/PlusJakartaSans';

  static Future<void> printReceipt(
    SaleData sale,
    ShopData? shop,
    ShopSettings settings,
  ) async {
    final Uint8List bytes = await buildPdf(sale, shop, settings);
    await Printing.layoutPdf(
      onLayout: (_) => bytes,
      name: fileName(sale),
      format: _format(settings),
    );
  }

  static Future<void> shareReceipt(
    SaleData sale,
    ShopData? shop,
    ShopSettings settings,
  ) async {
    await Printing.sharePdf(
      bytes: await buildPdf(sale, shop, settings),
      filename: '${fileName(sale)}.pdf',
    );
  }

  static String fileName(SaleData sale) => sale.invoiceNumber ?? 'Unsent-bill';

  static PdfPageFormat _format(ShopSettings settings) =>
      settings.printerWidth.startsWith('58')
          ? PdfPageFormat.roll57
          : PdfPageFormat.roll80;

  static Future<Uint8List> buildPdf(
    SaleData sale,
    ShopData? shop,
    ShopSettings settings,
  ) async {
    final pw.Font regular = pw.Font.ttf(
      await rootBundle.load('$_fontPath-Regular.ttf'),
    );
    final pw.Font bold = pw.Font.ttf(
      await rootBundle.load('$_fontPath-Bold.ttf'),
    );
    final pw.Document doc = pw.Document(
      title: fileName(sale),
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );
    doc.addPage(
      pw.Page(
        pageFormat: _format(settings),
        build: (_) => _receipt(sale, shop, settings),
      ),
    );
    return doc.save();
  }

  static pw.Widget _receipt(SaleData s, ShopData? shop, ShopSettings settings) {
    pw.Widget center(String t, {double size = 8, bool isBold = false}) =>
        pw.Text(
          t,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: size,
            fontWeight: isBold ? pw.FontWeight.bold : null,
          ),
        );
    pw.Widget row(String a, String b, {double size = 8, bool isBold = false}) {
      final pw.TextStyle style = pw.TextStyle(
        fontSize: size,
        fontWeight: isBold ? pw.FontWeight.bold : null,
      );
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: pw.Text(a, style: style)),
            pw.SizedBox(width: 4),
            pw.Text(b, style: style),
          ],
        ),
      );
    }

    pw.Widget line() => pw.Divider(
      height: 8,
      thickness: .6,
      borderStyle: pw.BorderStyle.dashed,
    );

    final List<String> header =
        settings.receiptHeader.split('\n').where((e) => e.isNotEmpty).toList();
    final String shopName =
        header.isNotEmpty ? header.first : shop?.name ?? 'Receipt';
    final String? gstin = shop?.gstin;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        center(shopName, size: 11, isBold: true),
        ...header.skip(1).map(center),
        if (shop?.address != null) center(shop!.address!),
        if (shop?.phone != null) center('Phone: ${shop!.phone}'),
        if (gstin != null) center('GSTIN: $gstin'),
        line(),
        row('Bill', s.invoiceNumber ?? 'To be sent', isBold: true),
        if (s.createdAt != null)
          row('Date', DateFormat('dd MMM yyyy, hh:mm a').format(s.createdAt!)),
        row('Customer', s.customerName),
        if (s.customer?.gstin != null) row('GSTIN', s.customer!.gstin!),
        if (s.cashierName != null) row('Cashier', s.cashierName!),
        if (s.isVoided) center('VOID', size: 12, isBold: true),
        line(),
        for (final SaleItemData i in s.items) ...[
          row(i.productName, Money.format(i.totalAmount), isBold: true),
          row(
            '${Quantity.format(i.quantityMilli)} ${i.unitCode} x ${Money.format(i.unitPrice)}',
            [
              if (i.hsnSac != null) 'HSN ${i.hsnSac}',
              'GST ${Quantity.format((i.taxRate * 1000).round())}%',
            ].join(', '),
            size: 7,
          ),
        ],
        line(),
        row('Subtotal', Money.format(s.subtotal)),
        if (s.discountAmount > 0)
          row('Discount', '-${Money.format(s.discountAmount)}'),
        row('Taxable value', Money.format(s.taxableAmount)),
        if (s.igstAmount > 0)
          row('IGST', Money.format(s.igstAmount))
        else ...[
          row('CGST', Money.format(s.cgstAmount)),
          row('SGST', Money.format(s.sgstAmount)),
        ],
        if (s.roundOff != 0) row('Round off', Money.format(s.roundOff)),
        line(),
        row('Total', Money.format(s.finalAmount), size: 12, isBold: true),
        for (final SaleTenderData t in s.tenders)
          row('Paid by ${t.method.label}', Money.format(t.amount)),
        if (settings.receiptFooter.isNotEmpty) ...[
          line(),
          center(settings.receiptFooter),
        ],
        pw.SizedBox(height: 12),
      ],
    );
  }
}
