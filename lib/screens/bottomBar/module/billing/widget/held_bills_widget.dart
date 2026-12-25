import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class HeldBillsWidget extends GetView<BillingViewModel> {
  const HeldBillsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        12.0.h.sizeBoxFromHeight(),
        CustomWidget.sectionTitle('Bills on hold'),
        Flexible(
          child: Obx(
            () => ListView(
              shrinkWrap: true,
              children: [
                if (controller.heldBills.isEmpty)
                  CustomWidget.messageWidget(
                    icon: Icons.pause_circle_outline_rounded,
                    title: 'No bills on hold',
                  ),
                for (final bill in controller.heldBills)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: CustomWidget.text(
                      bill.customer?.name ?? AppString.walkInCustomer,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitle: CustomWidget.text(
                      '@count items, held at @time'.trParams({
                        'count': '${bill.items.length}',
                        'time': showDate('hh:mm a', bill.heldAt),
                      }),
                      fontSize: AppFontSize.small,
                      color: AppColors.mutedTextColor,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomWidget.text(
                          Money.short(bill.total),
                          fontWeight: FontWeight.w700,
                          tabular: true,
                        ),
                        IconButton(
                          tooltip: 'Delete held bill'.tr,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.dangerColor,
                          ),
                          onPressed: () => controller.deleteHeldBill(bill),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      controller.recallBill(bill);
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
