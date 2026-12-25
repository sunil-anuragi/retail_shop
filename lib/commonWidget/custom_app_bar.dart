import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.isShowDrawer = false,
  });

  final String title;
  final List<Widget> actions;

  /// Menu button instead of back, for the main tabs.
  final bool isShowDrawer;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: const Border(bottom: BorderSide(color: AppColors.borderColor)),
      leading:
          isShowDrawer
              ? IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Get.find<BottomBarViewModel>().openDrawer(),
              )
              : null,
      title: CustomWidget.text(
        title,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        maxLine: 1,
      ),
      actions: actions,
    );
  }
}
