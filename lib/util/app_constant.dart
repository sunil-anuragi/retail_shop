import 'package:flutter/material.dart';

/// Colour roles, shared with the landing page. Violet is for the brand and
/// actions, solid turmeric for the main step on a dark surface (new bill, take
/// payment), pale turmeric for things still pending, and maroon only for
/// errors and destructive actions.
class AppColors {
  static const Color primaryColor = Color(0xFF5828A3);
  static const Color primaryLightColor = Color(0xFFEFE8FA);
  static const Color onPrimaryMutedColor = Color(0xFFEEE6FB);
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
  static const Color turmericDarkColor = Color(0xFFD4961A);

  /// Bars of the profit and loss graph. Checked to differ for colour-blind
  /// eyes too.
  static const Color chartProfitColor = Color(0xFF7647C9);
  static const Color chartLossColor = Color(0xFFC4472F);

  /// Background and icon colour of pictures and menu tiles. They only help to
  /// tell neighbours apart and never carry a meaning.
  static const List<(Color, Color)> tints = [
    (primaryLightColor, primaryColor),
    (Color(0xFFE3F3EC), Color(0xFF1C6B43)),
    (Color(0xFFFFF1D1), Color(0xFF7A4B00)),
    (Color(0xFFE4EEFB), Color(0xFF1F4E8C)),
    (Color(0xFFFBE7EF), Color(0xFF8A2456)),
    (Color(0xFFDFF3F3), Color(0xFF135E62)),
  ];
}

/// The only text sizes in the app. From [title] up they use the heading font.
class AppFontSize {
  static const double caption = 11; // tab labels, status chips
  static const double small = 12; // secondary details
  static const double body = 14; // everything that is read or typed
  static const double title = 16; // screens and sections
  static const double heading = 19;
  static const double amount = 24;
  static const double display = 30; // the one figure a screen is about
}

class AppString {
  static const String appName = 'Retail Billing';
  static const String appVersion = '1.0.0';

  /// Inter for reading: clear small text, and digits that line up.
  static const String fontFamily = 'Inter';

  /// The typeface of the logo and landing page, for headings and big totals.
  static const String headingFontFamily = 'PlusJakartaSans';

  /// For Hindi and Gujarati, which the two fonts above do not have.
  static const List<String> fontFallback = [
    'NotoSansDevanagari',
    'NotoSansGujarati',
  ];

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
  /// Also true for a phone on its side, which is too short to stack the bill.
  bool get isWideLayout {
    final Size size = MediaQuery.sizeOf(this);
    return size.width >= Global.wideLayoutWidth ||
        (size.width >= 600 && size.height < 500);
  }
}
