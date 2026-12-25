import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';
import 'package:retail_shop/screens/authentications/bindings/authentication_binding.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/bottomBar/bindings/bottom_bar_binding.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/add_customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/view/product_form_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/bindings/sale_return_binding.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_return_view.dart';
import 'package:retail_shop/screens/bottomBar/view/bottom_bar_view.dart';
import 'package:retail_shop/screens/drawer/audit/bindings/audit_binding.dart';
import 'package:retail_shop/screens/drawer/audit/view/audit_view.dart';
import 'package:retail_shop/screens/drawer/expense/bindings/expense_binding.dart';
import 'package:retail_shop/screens/drawer/expense/view/add_expense_view.dart';
import 'package:retail_shop/screens/drawer/expense/view/expense_view.dart';
import 'package:retail_shop/screens/drawer/gst/bindings/gst_binding.dart';
import 'package:retail_shop/screens/drawer/gst/view/gst_view.dart';
import 'package:retail_shop/screens/drawer/ledger/bindings/ledger_binding.dart';
import 'package:retail_shop/screens/drawer/ledger/view/ledger_view.dart';
import 'package:retail_shop/screens/drawer/purchase/bindings/purchase_binding.dart';
import 'package:retail_shop/screens/drawer/purchase/view/add_purchase_view.dart';
import 'package:retail_shop/screens/drawer/purchase/view/purchase_view.dart';
import 'package:retail_shop/screens/drawer/report/bindings/report_binding.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/setting/bindings/setting_binding.dart';
import 'package:retail_shop/screens/drawer/setting/view/setting_view.dart';
import 'package:retail_shop/screens/drawer/shift/bindings/shift_binding.dart';
import 'package:retail_shop/screens/drawer/shift/view/shift_view.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
import 'package:retail_shop/screens/drawer/stock/bindings/stock_movement_binding.dart';
import 'package:retail_shop/screens/drawer/stock/view/stock_movement_view.dart';
import 'package:retail_shop/screens/drawer/summary/bindings/summary_binding.dart';
import 'package:retail_shop/screens/drawer/summary/view/summary_view.dart';
import 'package:retail_shop/screens/drawer/supplier/bindings/supplier_binding.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_form_view.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_view.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';
import 'package:retail_shop/screens/splash/bindings/splash_binding.dart';
import 'package:retail_shop/screens/splash/view/splash_view.dart';

class AppPages {
  static const String initial = SplashView.splashView;
  static const Transition transition = Transition.cupertino;

  static final List<GetPage> routes = [
    GetPage(
      name: SplashView.splashView,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: LoginView.loginView,
      page: () => const LoginView(),
      binding: AuthenticationBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: BottomBarView.bottomBarView,
      page: () => const BottomBarView(),
      binding: BottomBarBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: BarcodeScannerView.barcodeScannerView,
      page: () => const BarcodeScannerView(),
      transition: transition,
    ),
    GetPage(
      name: CustomerView.customerView,
      page: () => const CustomerView(),
      transition: transition,
    ),
    GetPage(
      name: SaleDetailView.saleDetailView,
      page: () => const SaleDetailView(),
      transition: transition,
    ),
    GetPage(
      name: AddCustomerView.addCustomerView,
      page: () => const AddCustomerView(),
      transition: transition,
    ),
    GetPage(
      name: ReportView.reportView,
      page: () => const ReportView(),
      binding: ReportBinding(),
      transition: transition,
    ),
    GetPage(
      name: SyncView.syncView,
      page: () => const SyncView(),
      transition: transition,
    ),
    GetPage(
      name: ShopView.shopView,
      page: () => const ShopView(),
      transition: transition,
    ),
    GetPage(
      name: ShiftView.shiftView,
      page: () => const ShiftView(),
      binding: ShiftBinding(),
      transition: transition,
    ),
    GetPage(
      name: SaleReturnView.saleReturnView,
      page: () => const SaleReturnView(),
      binding: SaleReturnBinding(),
      transition: transition,
    ),
    GetPage(
      name: ExpenseView.expenseView,
      page: () => const ExpenseView(),
      binding: ExpenseBinding(),
      transition: transition,
    ),
    GetPage(
      name: AddExpenseView.addExpenseView,
      page: () => const AddExpenseView(),
      transition: transition,
    ),
    GetPage(
      name: SupplierView.supplierView,
      page: () => const SupplierView(),
      binding: SupplierBinding(),
      transition: transition,
    ),
    GetPage(
      name: SupplierFormView.supplierFormView,
      page: () => const SupplierFormView(),
      transition: transition,
    ),
    GetPage(
      name: LedgerView.ledgerView,
      page: () => const LedgerView(),
      binding: LedgerBinding(),
      transition: transition,
    ),
    GetPage(
      name: PurchaseView.purchaseView,
      page: () => const PurchaseView(),
      binding: PurchaseBinding(),
      transition: transition,
    ),
    GetPage(
      name: AddPurchaseView.addPurchaseView,
      page: () => const AddPurchaseView(),
      transition: transition,
    ),
    GetPage(
      name: ProductFormView.productFormView,
      page: () => const ProductFormView(),
      transition: transition,
    ),
    GetPage(
      name: StockMovementView.stockMovementView,
      page: () => const StockMovementView(),
      binding: StockMovementBinding(),
      transition: transition,
    ),
    GetPage(
      name: SummaryView.summaryView,
      page: () => const SummaryView(),
      binding: SummaryBinding(),
      transition: transition,
    ),
    GetPage(
      name: GstView.gstView,
      page: () => const GstView(),
      binding: GstBinding(),
      transition: transition,
    ),
    GetPage(
      name: SettingView.settingView,
      page: () => const SettingView(),
      binding: SettingBinding(),
      transition: transition,
    ),
    GetPage(
      name: AuditView.auditView,
      page: () => const AuditView(),
      binding: AuditBinding(),
      transition: transition,
    ),
  ];
}
