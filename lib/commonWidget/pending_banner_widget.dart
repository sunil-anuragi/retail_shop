import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Shown while any bill has not reached the server.
class PendingBannerWidget extends GetView<SyncController> {
  const PendingBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int count = controller.pending.length;
      if (count == 0) return const SizedBox.shrink();
      return Material(
        color: AppColors.pendingBgColor,
        child: InkWell(
          onTap: () => Get.toNamed(SyncView.syncView),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 20.r,
                  color: AppColors.pendingColor,
                ),
                10.0.w.sizeBoxFromWidth(),
                Expanded(
                  child: CustomWidget.text(
                    controller.refusedCount > 0
                        ? '@count bills need attention'.trParams({
                          'count': '${controller.refusedCount}',
                        })
                        : count == 1
                        ? '1 bill is waiting to be sent'
                        : '@count bills are waiting to be sent'.trParams({
                          'count': '$count',
                        }),
                    fontWeight: FontWeight.w600,
                    color: AppColors.pendingColor,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.pendingColor,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
