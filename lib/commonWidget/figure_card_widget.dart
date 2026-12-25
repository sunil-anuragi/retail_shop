import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Violet card on top of a list or report: one large amount and a few smaller
/// figures under it.
class FigureCardWidget extends StatelessWidget {
  final String title;
  final String amount;
  final String? caption;
  final IconData? icon;
  final List<(String label, String value)> figures;

  const FigureCardWidget({
    super.key,
    required this.title,
    required this.amount,
    this.caption,
    this.icon,
    this.figures = const [],
  });

  Widget _line(
    String text,
    double size,
    FontWeight weight, [
    Color color = AppColors.whiteColor,
  ]) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: CustomWidget.text(
      text,
      fontSize: size,
      fontWeight: weight,
      color: color,
      tabular: true,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryColor, AppColors.inkColor],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.turmericColor),
                6.0.w.sizeBoxFromWidth(),
              ],
              Expanded(
                child: CustomWidget.text(
                  title,
                  color: AppColors.onPrimaryMutedColor,
                ),
              ),
              if (caption != null)
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _line(
                      caption!,
                      AppFontSize.small,
                      FontWeight.w400,
                      AppColors.onPrimaryMutedColor,
                    ),
                  ),
                ),
            ],
          ),
          _line(amount, AppFontSize.amount, FontWeight.w800),
          if (figures.isNotEmpty) ...[
            8.0.h.sizeBoxFromHeight(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10.w,
              children: [
                for (final (label, value) in figures)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _line(value, AppFontSize.body, FontWeight.w700),
                        _line(
                          label,
                          AppFontSize.small,
                          FontWeight.w400,
                          AppColors.onPrimaryMutedColor,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
