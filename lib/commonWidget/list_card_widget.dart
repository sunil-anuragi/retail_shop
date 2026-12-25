import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// List row: what it is on the left, its amount on the right.
class ListCardWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? amount;
  final Color amountColor;
  final String? amountNote;
  final Widget? chip;
  final VoidCallback? onTap;

  const ListCardWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.amount,
    this.amountColor = AppColors.textColor,
    this.amountNote,
    this.chip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.text(
                      title,
                      fontWeight: FontWeight.w600,
                      maxLine: 2,
                    ),
                    if (subtitle != null) ...[
                      3.0.h.sizeBoxFromHeight(),
                      CustomWidget.text(
                        subtitle!,
                        fontSize: AppFontSize.small,
                        color: AppColors.mutedTextColor,
                        maxLine: 3,
                      ),
                    ],
                    if (chip != null) ...[6.0.h.sizeBoxFromHeight(), chip!],
                  ],
                ),
              ),
              if (amount != null) ...[
                10.0.w.sizeBoxFromWidth(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CustomWidget.text(
                      amount!,
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w700,
                      color: amountColor,
                      tabular: true,
                    ),
                    if (amountNote != null)
                      CustomWidget.text(
                        amountNote!,
                        fontSize: AppFontSize.small,
                        color: AppColors.mutedTextColor,
                        tabular: true,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
