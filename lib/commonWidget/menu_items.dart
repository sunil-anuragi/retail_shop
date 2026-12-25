import 'package:flutter/material.dart';
import 'package:retail_shop/enum/user_type.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/customer_view.dart';
import 'package:retail_shop/screens/drawer/audit/view/audit_view.dart';
import 'package:retail_shop/screens/drawer/expense/view/expense_view.dart';
import 'package:retail_shop/screens/drawer/gst/view/gst_view.dart';
import 'package:retail_shop/screens/drawer/purchase/view/purchase_view.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/setting/view/setting_view.dart';
import 'package:retail_shop/screens/drawer/shift/view/shift_view.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
import 'package:retail_shop/screens/drawer/stock/view/stock_movement_view.dart';
import 'package:retail_shop/screens/drawer/summary/view/summary_view.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_view.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';

/// A screen that is opened from Home or the More tab.
enum MenuEntry {
  customers('Customers', Icons.people_rounded, CustomerView.customerView),
  shifts('Shifts', Icons.schedule_rounded, ShiftView.shiftView),
  dayReport('Day report', Icons.bar_chart_rounded, ReportView.reportView),
  offlineBills('Offline bills', Icons.cloud_sync_rounded, SyncView.syncView),
  thisCounter('This counter', Icons.store_rounded, ShopView.shopView),
  purchases(
    'Purchases',
    Icons.shopping_basket_rounded,
    PurchaseView.purchaseView,
    UserType.manager,
  ),
  suppliers(
    'Suppliers',
    Icons.local_shipping_rounded,
    SupplierView.supplierView,
    UserType.manager,
  ),
  expenses(
    'Expenses',
    Icons.payments_rounded,
    ExpenseView.expenseView,
    UserType.manager,
  ),
  stockHistory(
    'Stock history',
    Icons.history_rounded,
    StockMovementView.stockMovementView,
    UserType.manager,
  ),
  profit(
    'Sales and profit',
    Icons.trending_up_rounded,
    SummaryView.summaryView,
    UserType.manager,
  ),
  gst(
    'GST report',
    Icons.request_quote_rounded,
    GstView.gstView,
    UserType.manager,
  ),
  settings(
    'Shop settings',
    Icons.settings_rounded,
    SettingView.settingView,
    UserType.manager,
  ),
  audit(
    'Audit log',
    Icons.fact_check_rounded,
    AuditView.auditView,
    UserType.owner,
  );

  const MenuEntry(
    this.title,
    this.icon,
    this.route, [
    this.leastRole = UserType.cashier,
  ]);

  final String title;
  final IconData icon;
  final String route;
  final UserType leastRole;

  /// [UserType] runs from the highest role to the lowest.
  bool isFor(UserType role) => role.index <= leastRole.index;

  /// On Home: only what is needed most days.
  static const List<MenuEntry> home = [
    customers,
    shifts,
    dayReport,
    purchases,
    expenses,
    profit,
  ];

  /// On the More tab, everything.
  static const List<(String, List<MenuEntry>)> groups = [
    ('Everyday', [customers, shifts, dayReport, offlineBills]),
    ('Stock and buying', [purchases, suppliers, stockHistory]),
    ('Money', [expenses, profit, gst]),
    ('Settings', [settings, thisCounter, audit]),
  ];
}
