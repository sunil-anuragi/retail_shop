import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/translations/gujarati.dart';
import 'package:retail_shop/translations/hindi.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/show_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Texts that are the same in every language, or are never shown.
const Set<String> _sameEverywhere = {
  // Tax words and codes, as printed on Indian bills.
  'GST', 'GST %', 'GSTIN', 'CGST', 'SGST', 'IGST', 'SKU', 'HSN / SAC', 'UPI',
  'Retail Billing', 'English', 'KR', 'IN',
  'Inter', 'PlusJakartaSans', 'NotoSansDevanagari', 'NotoSansGujarati',
  'BASE_URL', 'Accept', 'Authorization', 'X-Shop-Id', 'Idempotency-Key',
  'No query results', 'MMM', 'A',
};

/// Every text without a `$` that starts with a capital or a placeholder.
/// Adjacent pieces are one text.
Set<String> textsInCode() {
  final Set<String> found = {};
  final RegExp piece = RegExp(r"(?<![\w'])'((?:[^'\\\n]|\\.)*)'");
  for (final File file
      in Directory('lib').listSync(recursive: true).whereType<File>()) {
    final String path = file.path.replaceAll(r'\', '/');
    if (!path.endsWith('.dart') ||
        path.contains('/translations/') ||
        path.endsWith('receipt_service.dart')) {
      continue;
    }
    final String code = file
        .readAsStringSync()
        .split('\n')
        .where((l) => !l.trim().startsWith(RegExp('//|import ')))
        .join('\n');
    String text = '';
    int end = -1;
    void flush() {
      if (RegExp('^(@[a-z]|[A-Z])').hasMatch(text) && !text.contains(r'$')) {
        found.add(text.replaceAll(r"\'", "'"));
      }
      text = '';
    }

    for (final RegExpMatch m in piece.allMatches(code)) {
      if (end < 0 || code.substring(end, m.start).trim().isNotEmpty) flush();
      text += m[1]!;
      end = m.end;
    }
    flush();
  }
  return found;
}

List<String> params(String text) =>
    RegExp('@[a-z]+').allMatches(text).map((m) => m[0]!).toList()..sort();

void main() {
  tearDown(() => Get.locale = null);

  test('every text in the app has a Hindi and a Gujarati translation', () {
    final Set<String> texts = textsInCode();
    expect(texts.length, greaterThan(400));
    for (final (String name, Map<String, String> map) in [
      ('Hindi', hindi),
      ('Gujarati', gujarati),
    ]) {
      expect(
        texts.difference({...map.keys, ..._sameEverywhere}),
        isEmpty,
        reason: name,
      );
    }
    expect(hindi.keys.toSet(), gujarati.keys.toSet());
  });

  test('translations keep their placeholders and script', () {
    for (final (Map<String, String> map, String script, String other) in [
      (hindi, r'[\u0900-\u097F]', r'[\u0A80-\u0AFF]'),
      (gujarati, r'[\u0A80-\u0AFF]', r'[\u0900-\u0963\u0966-\u097F]'),
    ]) {
      map.forEach((key, value) {
        expect(params(value), params(key), reason: key);
        final bool isOnlyNames =
            key.replaceAll(RegExp('@[a-z]+|[^A-Za-z]|GST|HSN'), '').isEmpty;
        if (!isOnlyNames && key != '@rate on @amount') {
          expect(value, matches(RegExp(script)), reason: key);
        }
        expect(value, isNot(matches(RegExp(other))), reason: key);
      });
    }
  });

  test('screen dates follow the language and server dates do not', () async {
    await initializeDateFormatting();
    final DateTime day = DateTime(2026, 12, 25);
    expect(showDate('dd MMM yyyy', day), '25 Dec 2026');
    for (final AppLanguage language in [
      AppLanguage.hindi,
      AppLanguage.gujarati,
    ]) {
      Get.locale = language.locale;
      final String shown = showDate('dd MMM yyyy', day);
      expect(shown, startsWith('25 '));
      expect(shown, isNot(contains('Dec')));
      expect(BaseController().dateFormat.format(day), '2026-12-25');
    }
  });

  test('the chosen language is used on the next start', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppLanguage.load();
    expect(AppLanguage.current, AppLanguage.english);
    SharedPreferences.setMockInitialValues({'language': 'gu'});
    await AppLanguage.load();
    expect(Get.locale, const Locale('gu', 'IN'));
  });
}
