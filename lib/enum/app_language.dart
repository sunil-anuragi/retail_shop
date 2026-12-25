import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:retail_shop/util/user_details.dart';

/// Languages of the app. [label] is in the language itself, so that everyone
/// finds their own whatever language is on now.
enum AppLanguage {
  english('English', Locale('en', 'IN')),
  hindi('हिन्दी', Locale('hi', 'IN')),
  gujarati('ગુજરાતી', Locale('gu', 'IN'));

  const AppLanguage(this.label, this.locale);

  final String label;
  final Locale locale;

  static AppLanguage? _fromCode(String? code) =>
      AppLanguage.values.firstWhereOrNull((e) => e.locale.languageCode == code);

  static AppLanguage get current =>
      _fromCode(Get.locale?.languageCode) ?? english;

  /// Letters with marks above and below, which need more room than Latin.
  static bool get isIndic => current != english;

  /// The language chosen before, else the one of the device.
  static Future<void> load() async {
    final AppLanguage language =
        _fromCode(await UserDetails().getLanguage) ??
        _fromCode(PlatformDispatcher.instance.locale.languageCode) ??
        english;
    Get.locale = language.locale;
  }

  Future<void> use() async {
    if (this == current) return;
    await UserDetails().saveLanguage(locale.languageCode);
    Get.locale = locale;
    // Texts are looked up while building, so every open screen builds again.
    // What was typed and the open bill stay as they are.
    final WidgetsBinding binding = WidgetsBinding.instance;
    final Element? root = binding.rootElement;
    if (root != null) binding.buildOwner?.reassemble(root);
  }
}
