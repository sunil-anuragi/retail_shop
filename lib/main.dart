import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/routes/pages.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/translations/app_translations.dart';
import 'package:retail_shop/util/app_constant.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  // --dart-define=BASE_URL=... wins, so one checkout can build for any server.
  const String defined = String.fromEnvironment('BASE_URL');
  final String baseUrl =
      defined.isNotEmpty ? defined : dotenv.env['BASE_URL'] ?? '';
  if (baseUrl.isNotEmpty) ApiUrl.setBaseUrl(baseUrl);
  await AppLanguage.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return ScreenUtilInit(
      // Phones scale from the design size. Tablets and desktops use real sizes,
      // otherwise everything would be blown up to fill the width.
      designSize: size.width < 600 ? const Size(375, 812) : size,
      minTextAdapt: true,
      // Treats heights under 700 as 700, which must not touch real sizes.
      splitScreenMode: size.width < 600,
      builder:
          (context, child) => GetMaterialApp(
            title: AppString.appName,
            debugShowCheckedModeBanner: false,
            theme: _theme(),
            translations: AppTranslations(),
            locale: AppLanguage.current.locale,
            fallbackLocale: AppLanguage.english.locale,
            supportedLocales: [
              for (final AppLanguage e in AppLanguage.values) e.locale,
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            getPages: AppPages.routes,
            initialRoute: AppPages.initial,
          ),
    );
  }

  ThemeData _theme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppString.fontFamily,
      fontFamilyFallback: AppString.fontFallback,
      scaffoldBackgroundColor: AppColors.backgroundColor,
      dividerColor: AppColors.borderColor,
      dividerTheme: const DividerThemeData(color: AppColors.borderColor),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryColor,
        primary: AppColors.primaryColor,
        secondary: AppColors.turmericColor,
        onSecondary: AppColors.inkColor,
        error: AppColors.dangerColor,
        surface: AppColors.whiteColor,
        onSurface: AppColors.textColor,
      ),
    );
  }
}
