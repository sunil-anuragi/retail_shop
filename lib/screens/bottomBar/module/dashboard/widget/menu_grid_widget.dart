import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/grid_row_widget.dart';
import 'package:retail_shop/commonWidget/menu_items.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

/// The few screens used most days. The rest is on the More tab.
class MenuGridWidget extends GetView<DashboardViewModel> {
  const MenuGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        final int columns = box.maxWidth < 600 ? 3 : 6;
        return Obx(() {
          final List<MenuEntry> items =
              MenuEntry.home
                  .where((e) => e.isFor(controller.catalog.role))
                  .toList();
          return Column(
            spacing: 10.h,
            children: [
              for (
                int row = 0;
                row < GridRowWidget.rowCount(items.length, columns);
                row++
              )
                GridRowWidget<MenuEntry>(
                  items: items,
                  columns: columns,
                  row: row,
                  itemBuilder: _item,
                ),
            ],
          );
        });
      },
    );
  }

  Widget _item(MenuEntry entry) {
    final (Color background, Color color) =
        AppColors.tints[entry.index % AppColors.tints.length];
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(entry.route),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 12.h),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(entry.icon, size: 26.r, color: color),
              ),
              6.0.h.sizeBoxFromHeight(),
              CustomWidget.text(
                entry.title,
                fontSize: AppFontSize.small,
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.center,
                maxLine: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
