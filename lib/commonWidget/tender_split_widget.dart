import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Amount taken by each payment method, with its share of the total.
class TenderSplitWidget extends StatelessWidget {
  final DaySummary summary;

  const TenderSplitWidget({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final TenderType t in TenderType.values)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 7.h),
            child: Row(
              children: [
                Icon(t.icon, size: 20.r, color: AppColors.primaryColor),
                10.0.w.sizeBoxFromWidth(),
                SizedBox(
                  width: 60.w,
                  child: CustomWidget.text(
                    t.label,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3.r),
                    child: LinearProgressIndicator(
                      minHeight: 6.h,
                      value:
                          summary.total == 0
                              ? 0
                              : (summary.tenders[t] ?? 0) / summary.total,
                      color: AppColors.primaryColor,
                      backgroundColor: AppColors.primaryLightColor,
                    ),
                  ),
                ),
                12.0.w.sizeBoxFromWidth(),
                SizedBox(
                  width: 104.w,
                  child: CustomWidget.text(
                    Money.short(summary.tenders[t] ?? 0),
                    fontWeight: FontWeight.w600,
                    textAlign: TextAlign.end,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
