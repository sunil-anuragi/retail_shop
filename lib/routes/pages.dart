import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';
import 'package:retail_shop/screens/authentications/bindings/authentication_binding.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/bottomBar/bindings/bottom_bar_binding.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/view/payment_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/add_customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/view/bottom_bar_view.dart';
import 'package:retail_shop/screens/drawer/report/bindings/report_binding.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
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
      name: PaymentView.paymentView,
      page: () => const PaymentView(),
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
  ];
}
