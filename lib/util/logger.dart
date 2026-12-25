import 'package:flutter/foundation.dart';

void logger(dynamic msg) {
  if (kDebugMode) debugPrint('$msg');
}
