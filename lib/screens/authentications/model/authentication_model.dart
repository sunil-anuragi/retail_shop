import 'package:retail_shop/enum/user_type.dart';
import 'package:retail_shop/util/json_parse.dart';

class AuthenticationModel {
  String? tokenType;
  String? accessToken;
  UserData? user;
  ShopData? shop;

  AuthenticationModel({this.tokenType, this.accessToken, this.user, this.shop});

  factory AuthenticationModel.fromJson(Map<String, dynamic> json) =>
      AuthenticationModel(
        tokenType: json['token_type'],
        accessToken: json['access_token'],
        user: json['user'] == null ? null : UserData.fromJson(json['user']),
        shop: json['shop'] == null ? null : ShopData.fromJson(json['shop']),
      );

  Map<String, dynamic> toJson() => {
    'token_type': tokenType,
    'access_token': accessToken,
    'user': user?.toJson(),
    'shop': shop?.toJson(),
  };
}

class UserData {
  int? id;
  String? name;
  String? email;
  String? role;

  UserData({this.id, this.name, this.email, this.role});

  UserType get userType => UserType.fromString(role);

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    id: parseInt(json['id']),
    name: json['name'],
    email: json['email'],
    role: json['role'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
  };
}

class ShopData {
  int? id;
  String? name;
  String? legalName;
  String? gstin;
  String? stateCode;
  String? phone;
  String? email;
  String? address;

  ShopData({
    this.id,
    this.name,
    this.legalName,
    this.gstin,
    this.stateCode,
    this.phone,
    this.email,
    this.address,
  });

  factory ShopData.fromJson(Map<String, dynamic> json) => ShopData(
    id: parseInt(json['id']),
    name: json['name'],
    legalName: json['legal_name'],
    gstin: json['gstin'],
    stateCode: json['state_code'],
    phone: json['phone'],
    email: json['email'],
    address: json['address'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'legal_name': legalName,
    'gstin': gstin,
    'state_code': stateCode,
    'phone': phone,
    'email': email,
    'address': address,
  };
}
