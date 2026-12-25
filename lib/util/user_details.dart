import 'dart:convert';

import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app keeps on the device.
class UserDetails {
  static const String _keyUser = 'user';
  static const String _keyReference = 'reference';
  static const String _keyPendingSales = 'pending_sales';
  static const String _keyHeldBills = 'held_bills';
  static const String _keyCounter = 'counter_code';

  Future<void> saveUserDetails(AuthenticationModel authModel) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(authModel.toJson()));
  }

  Future<AuthenticationModel> get getSaveUserDetails async {
    final dynamic json = await _read(_keyUser);
    return json is Map<String, dynamic>
        ? AuthenticationModel.fromJson(json)
        : AuthenticationModel();
  }

  /// Bills not yet sent are kept on purpose: they are money already collected.
  Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
    await prefs.remove(_keyReference);
    await prefs.remove(_keyHeldBills);
  }

  Future<void> saveReference(Map<String, dynamic> json) =>
      _write(_keyReference, json);

  Future<Map<String, dynamic>?> get getReference async {
    final dynamic json = await _read(_keyReference);
    return json is Map<String, dynamic> ? json : null;
  }

  Future<void> savePendingSales(List<Map<String, dynamic>> sales) =>
      _write(_keyPendingSales, sales);

  Future<List<dynamic>> get getPendingSales async {
    final dynamic json = await _read(_keyPendingSales);
    return json is List ? json : [];
  }

  Future<void> saveHeldBills(List<Map<String, dynamic>> bills) =>
      _write(_keyHeldBills, bills);

  Future<List<dynamic>> get getHeldBills async {
    final dynamic json = await _read(_keyHeldBills);
    return json is List ? json : [];
  }

  Future<void> setCounterCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCounter, code);
  }

  Future<String> get getCounterCode async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCounter) ?? 'A';
  }

  Future<void> _write(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(key, jsonEncode(value))) {
      throw Exception('Could not save to this device');
    }
  }

  Future<dynamic> _read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final String? text = prefs.getString(key);
    return text == null ? null : jsonDecode(text);
  }
}
