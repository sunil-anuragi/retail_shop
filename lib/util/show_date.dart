import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// A date for the screen, with month names in the language of the app. Dates
/// for the server use a plain [DateFormat] and never change with the language.
String showDate(String pattern, DateTime date) {
  final String? language = Get.locale?.languageCode;
  return DateFormat(pattern, language == 'en' ? null : language).format(date);
}
