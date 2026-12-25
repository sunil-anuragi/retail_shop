import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/util/app_constant.dart';

class BaseController extends GetxController {
  /// Date format the API expects.
  final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

  void showError({String? msg}) {
    if (msg == null || msg.isEmpty) return;
    _show(msg, AppColors.dangerColor, Icons.error_outline_rounded);
  }

  void showSnack({required String msg}) =>
      _show(msg, AppColors.inkColor, Icons.check_circle_outline_rounded);

  void _show(String msg, Color color, IconData icon) {
    // Nothing to show it on yet (start-up, or a controller used without UI).
    if (Get.overlayContext == null) return;
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.rawSnackbar(
      messageText: Text(
        msg.tr,
        style: const TextStyle(
          color: AppColors.whiteColor,
          fontWeight: FontWeight.w500,
          fontSize: AppFontSize.small,
        ),
      ),
      icon: Icon(icon, color: AppColors.whiteColor),
      backgroundColor: color,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      maxWidth: 520,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 250),
    );
  }

  /// Get.back() would only close a message that is still on screen.
  void closeScreen([Object? result]) => Get.key.currentState?.pop(result);

  void removeUnFocusManager() => FocusManager.instance.primaryFocus?.unfocus();
}
