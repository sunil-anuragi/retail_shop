import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/language_widget.dart';
import 'package:retail_shop/commonWidget/menu_items.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Every screen that is not a tab, in groups.
class MoreView extends GetView<BottomBarViewModel> {
  const MoreView({super.key});

  Future<void> _logout() async {
    final int waiting = controller.sync.pending.length;
    final bool ok = await CustomWidget.confirmDialog(
      title: 'Log out?',
      message:
          waiting == 0
              ? 'You will need your email and password to log in again.'
              : '@count unsent bills stay on this device and are sent after the next login.'
                  .trParams({'count': '$waiting'}),
      confirmText: 'Log out',
    );
    if (ok) await controller.authViewModel.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'More'),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Obx(
            () => ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                _person(),
                for (final (String title, List<MenuEntry> entries)
                    in MenuEntry.groups)
                  _group(title, [
                    for (final MenuEntry e in entries)
                      if (e.isFor(controller.catalog.role)) _entry(e),
                    if (entries.contains(MenuEntry.thisCounter)) ...[
                      _tile(
                        'Language',
                        Icons.translate_rounded,
                        () => CustomWidget.bottomSheet(const LanguageSheet()),
                        trailing: CustomWidget.text(
                          AppLanguage.current.label,
                          color: AppColors.mutedTextColor,
                        ),
                      ),
                      _tile(
                        'Log out',
                        Icons.logout_rounded,
                        _logout,
                        color: AppColors.dangerColor,
                      ),
                    ],
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _person() {
    final auth = controller.authViewModel.authModel.value;
    return Row(
      children: [
        CircleAvatar(
          radius: 22.r,
          backgroundColor: AppColors.primaryLightColor,
          child: Icon(
            Icons.person_rounded,
            size: 24.r,
            color: AppColors.primaryColor,
          ),
        ),
        12.0.w.sizeBoxFromWidth(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomWidget.text(
                auth.user?.name ?? '',
                fontWeight: FontWeight.w700,
                maxLine: 1,
              ),
              CustomWidget.text(
                '${(auth.user?.userType.label ?? '').tr}, ${auth.shop?.name ?? ''}',
                fontSize: AppFontSize.small,
                color: AppColors.mutedTextColor,
                maxLine: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _group(String title, List<Widget> tiles) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4.w, 18.h, 4.w, 6.h),
          child: CustomWidget.text(
            title,
            fontSize: AppFontSize.small,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedTextColor,
          ),
        ),
        Material(
          color: AppColors.whiteColor,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
            side: const BorderSide(color: AppColors.borderColor),
          ),
          child: Column(children: tiles),
        ),
      ],
    );
  }

  Widget _entry(MenuEntry entry) {
    final int waiting = controller.sync.pending.length;
    return _tile(
      entry.title,
      entry.icon,
      () => Get.toNamed(entry.route),
      trailing:
          entry == MenuEntry.offlineBills && waiting > 0
              ? CustomWidget.statusChip(
                '@count to send'.trParams({'count': '$waiting'}),
                color: AppColors.pendingColor,
                background: AppColors.pendingBgColor,
              )
              : const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedTextColor,
              ),
    );
  }

  Widget _tile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    Widget? trailing,
    Color? color,
  }) => ListTile(
    minTileHeight: 50,
    leading: Icon(icon, color: color ?? AppColors.primaryColor),
    title: CustomWidget.text(
      title,
      fontWeight: FontWeight.w600,
      color: color ?? AppColors.textColor,
    ),
    trailing: trailing,
    onTap: onTap,
  );
}
