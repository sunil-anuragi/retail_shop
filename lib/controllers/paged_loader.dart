import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/util/app_constant.dart';

typedef PageResult<T> = ({List<T> data, int lastPage, int total});

/// Loads a paginated endpoint page by page as the list is scrolled.
class PagedLoader<T> {
  PagedLoader({
    required this.url,
    required this.parse,
    this.query,
    this.offlineData,
  }) {
    scrollController.addListener(() {
      if (scrollController.position.extentAfter < 400) loadMore();
    });
  }

  final String url;
  final PageResult<T> Function(Map<String, dynamic> json) parse;
  final Map<String, dynamic> Function()? query;

  /// Saved data to show when the server cannot be reached.
  final List<T> Function()? offlineData;

  final ScrollController scrollController = ScrollController();
  final Rx<ApiStatus<List<T>>> status = ApiStatus(data: <T>[]).obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isOfflineData = false.obs;
  final RxInt total = 0.obs;
  int _page = 1;
  int _lastPage = 1;

  /// A slow reply to an earlier search must not replace a newer one.
  int _requestId = 0;

  Future<void> reload() async {
    status.value.apiStatusType = ApiStatusType.loading;
    status.refresh();
    isLoadingMore.value = false;
    await _fetch(1, ++_requestId);
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value ||
        status.value.isLoading ||
        isOfflineData.value ||
        _page >= _lastPage) {
      return;
    }
    isLoadingMore.value = true;
    final int id = _requestId;
    await _fetch(_page + 1, id);
    if (id == _requestId) isLoadingMore.value = false;
  }

  Future<void> _fetch(int page, int id) async {
    await apiService.getRequest(
      url: url,
      query: {'page': page, 'per_page': Global.pageSize, ...?query?.call()},
      onSuccess: (data) {
        if (id != _requestId) return;
        final PageResult<T> result = parse(data['response']);
        _page = page;
        _lastPage = result.lastPage;
        total.value = result.total;
        isOfflineData.value = false;
        status.value = ApiStatus(
          data:
              page == 1 ? result.data : [...status.value.data, ...result.data],
        );
      },
      onError: (msg) => _failed(msg, page, id),
      onNetworkError: () {
        final List<T>? saved = page == 1 ? offlineData?.call() : null;
        if (saved == null || id != _requestId) {
          return _failed(AppString.noConnection, page, id);
        }
        isOfflineData.value = true;
        total.value = saved.length;
        status.value = ApiStatus(data: saved);
      },
    );
  }

  void _failed(String msg, int page, int id) {
    // A failed later page keeps the list; scrolling tries it again.
    if (id != _requestId || page > 1) return;
    status.value = ApiStatus(
      data: [],
      apiStatusType: ApiStatusType.error,
      errorMsg: msg,
    );
  }

  void dispose() => scrollController.dispose();
}
