import 'package:get/get.dart';
import 'package:retail_shop/translations/gujarati.dart';
import 'package:retail_shop/translations/hindi.dart';

/// The English text is the key, so a text without a translation still shows.
/// Printed bills, bill messages and codes such as GST or HSN stay in English.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'hi_IN': hindi,
    'gu_IN': gujarati,
  };
}
