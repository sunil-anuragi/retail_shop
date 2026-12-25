import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';
import 'package:retail_shop/util/app_constant.dart';

class CustomDrawerWidget extends GetView<BottomBarViewModel> {
  const CustomDrawerWidget({super.key});

  Future<void> _logout() async {
    Get.back();
    final int waiting = controller.sync.pending.length;
    final bool ok = await CustomWidget.confirmDialog(
      title: 'Log out?',
      message:
          waiting == 0
              ? 'You will need your email and password to log in again.'
              : '$waiting unsent bills stay on this device and are sent after the next login.',
      confirmText: 'Log out',
    );
    if (ok) await controller.authViewModel.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.whiteColor,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.inkColor,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 24,
              20,
              20,
            ),
            child: Obx(() {
              final auth = controller.authViewModel.authModel.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomWidget.text(
                    auth.shop?.name ?? AppString.appName,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteColor,
                  ),
                  6.0.h.sizeBoxFromHeight(),
                  CustomWidget.text(
                    '${auth.user?.name ?? ''} (${auth.user?.userType.label ?? ''})',
                    color: AppColors.inkMutedColor,
                  ),
                ],
              );
            }),
          ),
          8.0.h.sizeBoxFromHeight(),
          _tile('Day report', Icons.bar_chart_rounded, ReportView.reportView),
          Obx(
            () => _tile(
              'Offline bills',
              Icons.cloud_sync_outlined,
              SyncView.syncView,
              trailing:
                  controller.sync.pending.isEmpty
                      ? null
                      : CustomWidget.statusChip(
                        '${controller.sync.pending.length} to send',
                        color: AppColors.pendingColor,
                        background: AppColors.pendingBgColor,
                      ),
            ),
          ),
          _tile('Shop and counter', Icons.store_outlined, ShopView.shopView),
          const Spacer(),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              leading: const Icon(
                Icons.logout_rounded,
                color: AppColors.dangerColor,
              ),
              title: CustomWidget.text(
                'Log out',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.dangerColor,
              ),
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(String title, IconData icon, String route, {Widget? trailing}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryColor),
      title: CustomWidget.text(
        title,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      trailing: trailing,
      onTap: () {
        Get.back();
        Get.toNamed(route);
      },
    );
  }
}
