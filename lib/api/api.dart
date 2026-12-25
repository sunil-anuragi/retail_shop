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
  static String saleReturns(int id) => 'sales/$id/returns';
  static String voidSale(int id) => 'sales/$id/void';
  static const String approveDiscount = 'approvals/discount';
  static const String syncReference = 'sync/reference';
  static const String syncSales = 'sync/sales';
  static const String syncStatus = 'sync/status';

  // Shop management
  static const String shifts = 'shifts';
  static String closeShift(int id) => 'shifts/$id/close';
  static const String expenses = 'expenses';
  static String cancelExpense(int id) => 'expenses/$id/cancel';
  static const String suppliers = 'suppliers';
  static String supplier(int id) => 'suppliers/$id';
  static const String purchases = 'purchases';
  static String purchase(int id) => 'purchases/$id';

  /// [party] is [customers] or [suppliers].
  static String ledger(String party, int id) => '$party/$id/ledger';
  static String payments(String party, int id) => '$party/$id/payments';
  static String product(int id) => 'products/$id';
  static const String stockMovements = 'stock/movements';
  static const String stockAdjustments = 'stock/adjustments';
  static const String reportSummary = 'reports/summary';
  static const String gstSummary = 'gst/summary';
  static const String gstExport = 'gst/export';
  static const String settings = 'settings';
  static const String audit = 'audit';
  static const String auditVerify = 'audit/verify';
}
