import 'package:flutter/material.dart';

/// Colour roles. Violet is for brand and actions, maroon only for errors and
/// destructive actions, turmeric only for things still pending.
class AppColors {
  static const Color primaryColor = Color(0xFF5828A3);
  static const Color primaryLightColor = Color(0xFFEFE8FA);
  static const Color inkColor = Color(0xFF25143F);
  static const Color inkMutedColor = Color(0xFFC9BBE0);

  static const Color backgroundColor = Color(0xFFF6F5F9);
  static const Color whiteColor = Colors.white;
  static const Color textColor = Color(0xFF1C1427);
  static const Color mutedTextColor = Color(0xFF625A70);
  static const Color borderColor = Color(0xFFE1DDE9);

  static const Color dangerColor = Color(0xFF8B271A);
  static const Color dangerBgColor = Color(0xFFFBECE9);
  static const Color successColor = Color(0xFF1C6B43);
  static const Color successBgColor = Color(0xFFE6F4EC);
  static const Color pendingColor = Color(0xFF7A4B00);
  static const Color pendingBgColor = Color(0xFFFFF1D1);
  static const Color turmericColor = Color(0xFFF2B632);
}

class AppString {
  static const String appName = 'Retail Billing';
  static const String appVersion = '1.0.0';
  static const String fontFamily = 'PlusJakartaSans';
  static const String walkInCustomer = 'Walk-in customer';
  static const String noConnection =
      'Cannot reach the server. Check the internet connection.';
}

class Global {
  static const int shimmerAnimationTime = 900;

  /// From this width the app uses side navigation and a two-pane bill.
  static const double wideLayoutWidth = 840;
  static const int pageSize = 25;
}

extension SizeBoxWidget on double {
  Widget sizeBoxFromHeight() => SizedBox(height: this);

  Widget sizeBoxFromWidth() => SizedBox(width: this);
}

extension ScreenWidth on BuildContext {
  bool get isWideLayout =>
      MediaQuery.sizeOf(this).width >= Global.wideLayoutWidth;
}
