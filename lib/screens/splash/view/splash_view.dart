import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/brand_logo_widget.dart';
import 'package:retail_shop/screens/splash/viewModel/splash_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class SplashView extends GetView<SplashViewModel> {
  static const splashView = '/splashView';

  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Center(child: BrandLogo(height: 56.r)),
        ),
      ),
    );
  }
}
