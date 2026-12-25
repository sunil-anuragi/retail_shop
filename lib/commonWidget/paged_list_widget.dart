import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// List for a [PagedLoader] with refresh, paging, empty and error states.
class PagedListWidget<T> extends StatelessWidget {
  final PagedLoader<T> loader;
  final Widget Function(T item) itemBuilder;
  final Widget emptyWidget;

  const PagedListWidget({
    super.key,
    required this.loader,
    required this.itemBuilder,
    required this.emptyWidget,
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
                fontSize: 13,
                color: AppColors.pendingColor,
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: loader.reload,
              child: ApiStatusManageWidget<List<T>>(
                apiStatus: loader.status.value,
                loadingWidget: CustomWidget.listShimmer(),
                customNoDataFound: emptyWidget,
                onRetry: loader.reload,
                child: ListView.separated(
                  controller: loader.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.r),
                  itemCount: data.length + (isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, __) => 8.0.h.sizeBoxFromHeight(),
                  itemBuilder:
                      (context, i) =>
                          i == data.length
                              ? Center(child: CustomWidget.customLoader())
                              : itemBuilder(data[i]),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
