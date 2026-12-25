import 'package:retail_shop/util/json_parse.dart';

class CustomerModel {
  int currentPage;
  int lastPage;
  int total;
  List<CustomerData> data;

  CustomerModel({
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.data = const [],
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
    currentPage: parseInt(json['current_page']) ?? 1,
    lastPage: parseInt(json['last_page']) ?? 1,
    total: parseInt(json['total']) ?? 0,
    data: parseList(json['data'], CustomerData.fromJson),
  );
}

class CustomerData {
  int id;
  String name;
  String? phone;
  String? address;
  String? gstin;
  String? stateCode;

  /// Paise. Null means no limit; 0 means credit is not allowed.
  int? creditLimit;
  int openingBalance;

  CustomerData({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.gstin,
    this.stateCode,
    this.creditLimit,
    this.openingBalance = 0,
  });

  bool get allowsCredit => creditLimit == null || creditLimit! > 0;

  factory CustomerData.fromJson(Map<String, dynamic> json) => CustomerData(
    id: parseInt(json['id'])!,
    name: '${json['name'] ?? ''}',
    phone: json['phone'],
    address: json['address'],
    gstin: json['gstin'],
    stateCode: json['state_code'],
    creditLimit: parseInt(json['credit_limit']),
    openingBalance: parseInt(json['opening_balance']) ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'address': address,
    'gstin': gstin,
    'state_code': stateCode,
    'credit_limit': creditLimit,
    'opening_balance': openingBalance,
  };
}
