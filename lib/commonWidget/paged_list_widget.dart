import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/grid_row_widget.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// List for a [PagedLoader] with refresh, paging, empty and error states.
class PagedListWidget<T> extends StatelessWidget {
  final PagedLoader<T> loader;
  final Widget Function(T item) itemBuilder;
  final Widget emptyWidget;

  /// Scrolls away with the list.
  final Widget? header;

  /// Pull to refresh, when more than the list has to be loaded.
  final Future<void> Function()? onRefresh;

  /// Cards side by side instead of one item per line.
  final bool isGrid;

  const PagedListWidget({
    super.key,
    required this.loader,
    required this.itemBuilder,
    required this.emptyWidget,
    this.isGrid = false,
    this.header,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<T> data = loader.status.value.data;
      final bool isLoadingMore = loader.isLoadingMore.value;
      return Column(
        children: [
          if (loader.isOfflineData.value)
            Container(
              width: double.infinity,
              color: AppColors.pendingBgColor,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: CustomWidget.text(
                'No connection. Showing the copy saved on this device.',
                fontSize: AppFontSize.small,
                color: AppColors.pendingColor,
              ),
            ),
          if (header != null && data.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: header,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh ?? loader.reload,
              child: ApiStatusManageWidget<List<T>>(
                apiStatus: loader.status.value,
                loadingWidget: CustomWidget.listShimmer(),
                customNoDataFound: emptyWidget,
                onRetry: loader.reload,
                child: LayoutBuilder(
                  builder: (_, box) {
                    final int columns = isGrid ? gridColumns(box.maxWidth) : 1;
                    final int rows = GridRowWidget.rowCount(
                      data.length,
                      columns,
                    );
                    final int first = header == null ? 0 : 1;
                    return ListView.separated(
                      controller: loader.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(16.r),
                      itemCount: first + rows + (isLoadingMore ? 1 : 0),
                      separatorBuilder:
                          (_, __) =>
                              (isGrid ? 10.0 : 8.0).h.sizeBoxFromHeight(),
                      itemBuilder: (_, index) {
                        if (index < first) return header!;
                        final int i = index - first;
                        if (i == rows) {
                          return Center(child: CustomWidget.customLoader());
                        }
                        if (!isGrid) return itemBuilder(data[i]);
                        return GridRowWidget<T>(
                          items: data,
                          columns: columns,
                          row: i,
                          itemBuilder: itemBuilder,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
