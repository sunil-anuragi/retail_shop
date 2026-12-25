enum ApiStatusType { none, loading, error }

/// Data for a screen together with the state of the request that loads it.
class ApiStatus<T> {
  T data;
  ApiStatusType apiStatusType;
  String? errorMsg;

  ApiStatus({
    required this.data,
    this.apiStatusType = ApiStatusType.none,
    this.errorMsg,
  });

  bool get isLoading => apiStatusType == ApiStatusType.loading;
  bool get isError => apiStatusType == ApiStatusType.error;
}
