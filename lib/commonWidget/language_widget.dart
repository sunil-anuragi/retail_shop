import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/util/app_constant.dart';

/// The languages side by side, for the violet header of the login screen.
class LanguageBar extends StatelessWidget {
  const LanguageBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      children: [
        for (final AppLanguage language in AppLanguage.values)
          _chip(language, language == AppLanguage.current),
      ],
    );
  }

  Widget _chip(AppLanguage language, bool isSelected) => Semantics(
    button: true,
    selected: isSelected,
    child: Material(
      color: isSelected ? AppColors.turmericColor : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color:
              isSelected
                  ? AppColors.turmericColor
                  : AppColors.onPrimaryMutedColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: language.use,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 72),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: CustomWidget.text(
              language.label,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.inkColor : AppColors.whiteColor,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Opens from the More tab.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        12.0.h.sizeBoxFromHeight(),
        CustomWidget.sectionTitle('Language'),
        for (final AppLanguage language in AppLanguage.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: language == AppLanguage.current,
            title: CustomWidget.text(
              language.label,
              fontWeight: FontWeight.w600,
            ),
            trailing:
                language == AppLanguage.current
                    ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primaryColor,
                    )
                    : null,
            onTap: () {
              Get.back();
              language.use();
            },
          ),
      ],
    );
  }
}
