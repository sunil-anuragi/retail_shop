import 'package:retail_shop/util/json_parse.dart';

/// `GET reports/summary`. All amounts are in paise.
class ShopSummary {
  int billCount;
  int grossSales;
  int discount;
  int taxable;
  int gst;
  int netSales;
  int refunds;
  int costOfGoods;
  int grossProfit;
  int expenses;
  int stockValue;
  List<(String name, int quantityMilli, int amount)> topProducts;

  ShopSummary({
    this.billCount = 0,
    this.grossSales = 0,
    this.discount = 0,
    this.taxable = 0,
    this.gst = 0,
    this.netSales = 0,
    this.refunds = 0,
    this.costOfGoods = 0,
    this.grossProfit = 0,
    this.expenses = 0,
    this.stockValue = 0,
    this.topProducts = const [],
  });

  int get profitAfterExpenses => grossProfit - expenses;

  factory ShopSummary.fromJson(Map<String, dynamic> json) => ShopSummary(
    billCount: parseInt(json['bill_count']) ?? 0,
    grossSales: parseInt(json['gross_sales']) ?? 0,
    discount: parseInt(json['discount']) ?? 0,
    taxable: parseInt(json['taxable']) ?? 0,
    gst: parseInt(json['gst']) ?? 0,
    netSales: parseInt(json['net_sales']) ?? 0,
    refunds: parseInt(json['refunds']) ?? 0,
    costOfGoods: parseInt(json['cost_of_goods']) ?? 0,
    grossProfit: parseInt(json['gross_profit']) ?? 0,
    expenses: parseInt(json['expenses']) ?? 0,
    stockValue: parseInt(json['stock_value']) ?? 0,
    topProducts: parseList(
      json['top_products'],
      (e) => (
        '${e['name'] ?? ''}',
        parseMilli(e['quantity']),
        parseInt(e['amount']) ?? 0,
      ),
    ),
  );
}
