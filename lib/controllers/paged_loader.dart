import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/json_parse.dart';

typedef PageResult<T> = ({List<T> data, int lastPage, int total});

/// Reads a Laravel paginator whose rows are made by [fromJson].
PageResult<T> parsePage<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) fromJson,
) => (
  data: parseList(json['data'], fromJson),
  lastPage: parseInt(json['last_page']) ?? 1,
  total: parseInt(json['total']) ?? 0,
);

/// Loads a paginated endpoint page by page as the list is scrolled.
class PagedLoader<T> {
  PagedLoader({
    required this.url,
    required this.parse,
    this.query,
    this.offlineData,
    this.keep,
    this.isPast,
  }) {
    scrollController.addListener(() {
      if (scrollController.position.extentAfter < 400) loadMore();
    });
  }

  final String url;
  final PageResult<T> Function(Map<String, dynamic> json) parse;
  final Map<String, dynamic> Function()? query;

  /// Saved data to show when the server cannot be reached. Null for none.
  final List<T>? Function()? offlineData;

  /// Leaves out rows the server cannot filter by itself. Pages are read until a
  /// few rows are found, or until [isPast] says that no later page has any.
  final bool Function(T row)? keep;
  final bool Function(List<T> page)? isPast;

  static const int _fewRows = 10;

  final ScrollController scrollController = ScrollController();
  final Rx<ApiStatus<List<T>>> status = ApiStatus(data: <T>[]).obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isOfflineData = false.obs;
  final RxInt total = 0.obs;
  int _page = 1;
  int _lastPage = 1;

  /// A slow reply to an earlier search must not replace a newer one.
  int _requestId = 0;

  bool get hasMore => _page < _lastPage;

  /// For another filter: the rows on screen do not belong to it.
  Future<void> restart() {
    status.value = ApiStatus(data: []);
    return reload();
  }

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

  Future<void> _fetch(int page, int id, [int found = 0]) async {
    bool isShort = false;
    await apiService.getRequest(
      url: url,
      query: {'page': page, 'per_page': Global.pageSize, ...?query?.call()},
      onSuccess: (data) {
        if (id != _requestId) return;
        final PageResult<T> result = parse(data['response']);
        _page = page;
        final bool isEnd = isPast?.call(result.data) ?? false;
        _lastPage = isEnd ? page : result.lastPage;
        final bool Function(T row)? isKept = keep;
        final List<T> rows =
            isKept == null ? result.data : result.data.where(isKept).toList();
        found += rows.length;
        isShort = isKept != null && found < _fewRows && hasMore;
        total.value = result.total;
        isOfflineData.value = false;
        status.value = ApiStatus(
          data: page == 1 ? rows : [...status.value.data, ...rows],
          apiStatusType:
              isShort && !isLoadingMore.value
                  ? ApiStatusType.loading
                  : ApiStatusType.none,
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
    if (isShort && id == _requestId) await _fetch(page + 1, id, found);
  }

  void _failed(String msg, int page, int id) {
    // A failed later page keeps the list; scrolling tries it again.
    if (id != _requestId || page > 1 && !status.value.isLoading) return;
    status.value = ApiStatus(
      data: [],
      apiStatusType: ApiStatusType.error,
      errorMsg: msg,
    );
  }

  void dispose() => scrollController.dispose();
}
