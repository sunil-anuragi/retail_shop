/// Endpoints from the backend `routes/api.php`.
class ApiUrl {
  static String _baseUrl = 'http://localhost:8003';
  static String get baseUrl => '$_baseUrl/api/v1/';

  static void setBaseUrl(String url) {
    _baseUrl = url.trim().replaceFirst(RegExp(r'/+$'), '');
  }

  static const String health = 'health';
  static const String login = 'auth/login';
  static const String me = 'auth/me';
  static const String logout = 'auth/logout';
  static const String products = 'products';
  static const String productLookup = 'products/lookup';
  static const String customers = 'customers';
  static const String sales = 'sales';
  static String saleDetail(int id) => 'sales/$id';
  static const String syncReference = 'sync/reference';
  static const String syncSales = 'sync/sales';
  static const String syncStatus = 'sync/status';
}
