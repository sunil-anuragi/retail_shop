import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/shop_summary_loader.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/drawer/expense/model/expense_model.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/save_controller.dart';

class ExpenseViewModel extends SaveController
    with ListSearch, ShopSummaryLoader {
  final Rx<DateTimeRange> range = DateRanges.thisMonth.obs;

  /// Spent in [range], in paise. Null until loaded.
  final RxnInt totalRange = RxnInt();

  /// Paise. Null until loaded.
  final RxnInt totalToday = RxnInt();
  final RxnInt totalMonth = RxnInt();

  late final PagedLoader<ExpenseData> expenses = PagedLoader(
    url: ApiUrl.expenses,
    query:
        () => {
          ...searchQuery,
          if (range.value.isOneDay)
            'date': dateFormat.format(range.value.start)
          else
            'per_page': 100,
        },
    // The server filters by one day only. It sends the newest dates first.
    keep: (e) => range.value.isOneDay || range.value.holds(e.date),
    isPast:
        (page) =>
            !range.value.isOneDay &&
            page.any((e) => e.date?.isBefore(range.value.start) ?? false),
    parse: (json) {
      totalToday.value = parseInt(json['total_today']);
      totalMonth.value = parseInt(json['total_month']);
      return parsePage(json, ExpenseData.fromJson);
    },
  );

  @override
  void onInit() {
    super.onInit();
    reload();
    reloadOnSearch(expenses);
  }

  void selectRange(DateTimeRange value) {
    range.value = value;
    totalRange.value = null;
    expenses.restart();
    _getTotal();
  }

  Future<void> reload() => Future.wait([expenses.reload(), _getTotal()]);

  Future<void> _getTotal() async {
    final DateTimeRange asked = range.value;
    final result = await fetchSummary(asked);
    if (asked != range.value) return;
    totalRange.value = result.isError ? null : result.data.expenses;
  }

  @override
  void onClose() {
    expenses.dispose();
    super.onClose();
  }

  /// API calling for save an expense; closes the form
  Future<void> addExpense({
    required String category,
    required int amount,
    required PaymentMethod method,
    required DateTime date,
    required String notes,
  }) async {
    final reply = await save(ApiUrl.expenses, {
      'category': category,
      'amount': amount,
      'payment_method': method.code,
      'expense_date': dateFormat.format(date),
      if (notes.isNotEmpty) 'notes': notes,
    });
    if (reply == null) return;
    closeScreen();
    showSnack(msg: 'Expense saved');
    reload();
  }

  Future<bool> cancel(ExpenseData expense, String reason) async {
    final reply = await save(ApiUrl.cancelExpense(expense.id), {
      'reason': reason,
    });
    if (reply == null) return false;
    showSnack(msg: 'Expense cancelled');
    reload();
    return true;
  }
}
