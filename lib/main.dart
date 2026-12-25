import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/routes/pages.dart';
import 'package:retail_shop/util/app_constant.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  final String? baseUrl = dotenv.env['BASE_URL'];
  if (baseUrl != null && baseUrl.isNotEmpty) ApiUrl.setBaseUrl(baseUrl);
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
      splitScreenMode: true,
      builder:
          (context, child) => GetMaterialApp(
            title: AppString.appName,
            debugShowCheckedModeBanner: false,
            theme: _theme(),
            getPages: AppPages.routes,
            initialRoute: AppPages.initial,
          ),
    );
  }

  ThemeData _theme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppString.fontFamily,
      scaffoldBackgroundColor: AppColors.backgroundColor,
      dividerColor: AppColors.borderColor,
      dividerTheme: const DividerThemeData(color: AppColors.borderColor),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryColor,
        primary: AppColors.primaryColor,
        error: AppColors.dangerColor,
        surface: AppColors.whiteColor,
        onSurface: AppColors.textColor,
      ),
    );
  }
}
