import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/splash/viewModel/splash_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class SplashView extends GetView<SplashViewModel> {
  static const splashView = '/splashView';

  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 64.r,
              color: AppColors.turmericColor,
            ),
            16.0.h.sizeBoxFromHeight(),
            CustomWidget.text(
              AppString.appName,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.whiteColor,
            ),
          ],
        ),
      ),
    );
  }
}
