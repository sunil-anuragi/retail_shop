import 'package:retail_shop/util/json_parse.dart';

class SupplierData {
  int id;
  String name;
  String? phone;
  String? gstin;
  String? address;

  /// Paise the shop owes this supplier. Below zero is an advance.
  int balance;

  SupplierData({
    required this.id,
    required this.name,
    this.phone,
    this.gstin,
    this.address,
    this.balance = 0,
  });

  factory SupplierData.fromJson(Map<String, dynamic> json) => SupplierData(
    id: parseInt(json['id'])!,
    name: '${json['name'] ?? ''}',
    phone: parseText(json['phone']),
    gstin: parseText(json['gstin']),
    address: parseText(json['address']),
    balance: parseInt(json['current_balance']) ?? 0,
  );
}
