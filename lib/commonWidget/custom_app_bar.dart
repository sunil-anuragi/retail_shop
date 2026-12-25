import 'package:flutter/material.dart';
import 'package:retail_shop/commonWidget/brand_logo_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.isShowLogo = false,
    this.onBack,
  });

  final String title;
  final List<Widget> actions;

  final bool isShowLogo;

  /// Back button for a step inside a tab.
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: onBack != null ? BackButton(onPressed: onBack) : null,
      titleSpacing:
          onBack != null || ModalRoute.canPopOf(context) == true ? 4 : 16,
      title: Row(
        children: [
          if (isShowLogo) ...[
            const BrandMark(size: 32),
            10.0.sizeBoxFromWidth(),
          ],
          Flexible(
            child: CustomWidget.text(
              title,
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w700,
              color: AppColors.whiteColor,
              maxLine: 1,
            ),
          ),
        ],
      ),
      actions: actions,
    );
  }
}
