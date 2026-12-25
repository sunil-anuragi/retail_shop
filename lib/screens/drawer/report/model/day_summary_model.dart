import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';

class GstSlab {
  final double rate;
  int taxable = 0;
  int tax = 0;

  GstSlab(this.rate);
}

class TopItem {
  final String name;
  final String unitCode;
  int quantityMilli = 0;
  int amount = 0;

  TopItem(this.name, this.unitCode);
}

/// Totals for a set of sales. The API has no report endpoint, so these are
/// added up from the invoices themselves. Voided bills are left out.
class DaySummary {
  int billCount = 0;
  int total = 0;
  int discount = 0;
  int taxable = 0;
  int cgst = 0;
  int sgst = 0;
  int igst = 0;
  final Map<TenderType, int> tenders = {};
  List<GstSlab> gstSlabs = [];
  List<TopItem> topItems = [];

  int get averageBill => billCount == 0 ? 0 : (total / billCount).round();

  DaySummary();

  factory DaySummary.fromSales(Iterable<SaleData> sales) {
    final DaySummary s = DaySummary();
    final Map<double, GstSlab> slabs = {};
    final Map<String, TopItem> items = {};
    for (final SaleData sale in sales.where((e) => !e.isVoided)) {
      s.billCount++;
      s.total += sale.finalAmount;
      s.discount += sale.discountAmount;
      s.taxable += sale.taxableAmount;
      s.cgst += sale.cgstAmount;
      s.sgst += sale.sgstAmount;
      s.igst += sale.igstAmount;
      for (final SaleTenderData t in sale.tenders) {
        s.tenders[t.method] = (s.tenders[t.method] ?? 0) + t.amount;
      }
      for (final SaleItemData i in sale.items) {
        final GstSlab slab = slabs.putIfAbsent(
          i.taxRate,
          () => GstSlab(i.taxRate),
        );
        slab.taxable += i.taxableAmount;
        slab.tax += i.taxAmount;
        final TopItem item = items.putIfAbsent(
          '${i.productId ?? i.productName}',
          () => TopItem(i.productName, i.unitCode),
        );
        item.quantityMilli += i.quantityMilli;
        item.amount += i.totalAmount;
      }
    }
    s.gstSlabs =
        slabs.values.toList()..sort((a, b) => a.rate.compareTo(b.rate));
    s.topItems =
        items.values.toList()..sort((a, b) => b.amount.compareTo(a.amount));
    return s;
  }
}
