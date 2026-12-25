import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app keeps on the device.
class UserDetails {
  static const String _keyUser = 'user';
  static const String _keyReference = 'reference';
  static const String _keyPendingSales = 'pending_sales';
  static const String _keyHeldBills = 'held_bills';
  static const String _keyCounter = 'counter_code';
  static const String _keySoldCounts = 'sold_counts';
  static const String _keyPhoto = 'photo_key';
  static const String _keyLanguage = 'language';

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
    await prefs.remove(_keySoldCounts);
  }

  /// A large catalogue is encoded off the main thread so billing stays smooth.
  Future<void> saveReference(Map<String, dynamic> json) async {
    final dynamic products = json['products'];
    final bool isLarge = products is List && products.length > 200;
    await _writeText(
      _keyReference,
      isLarge ? await compute(jsonEncode, json) : jsonEncode(json),
    );
  }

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

  Future<void> saveSoldCounts(Map<int, int> counts) => _write(_keySoldCounts, {
    for (final MapEntry<int, int> e in counts.entries) '${e.key}': e.value,
  });

  Future<Map<int, int>> get getSoldCounts async {
    final dynamic json = await _read(_keySoldCounts);
    if (json is! Map) return {};
    return {
      for (final MapEntry<dynamic, dynamic> e in json.entries)
        int.parse('${e.key}'): e.value as int,
    };
  }

  Future<void> setCounterCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCounter, code);
  }

  Future<String> get getCounterCode async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCounter) ?? 'A';
  }

  /// The product a photo is being taken for, see `ProductPhotos`.
  Future<void> savePhotoKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPhoto, key);
  }

  Future<String?> get getPhotoKey async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhoto);
  }

  /// Kept when logging out: it belongs to the device, not to the person.
  Future<void> saveLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, code);
  }

  /// Null until someone has chosen a language.
  Future<String?> get getLanguage async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage);
  }

  Future<void> _write(String key, Object value) =>
      _writeText(key, jsonEncode(value));

  Future<void> _writeText(String key, String text) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(key, text)) {
      throw Exception('Could not save to this device');
    }
  }

  Future<dynamic> _read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final String? text = prefs.getString(key);
    if (text == null) return null;
    return text.length > 200000 ? compute(jsonDecode, text) : jsonDecode(text);
  }
}
