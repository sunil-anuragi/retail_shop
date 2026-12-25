import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/util/app_constant.dart';

double contrast(Color a, Color b) {
  final double x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('text is readable on every surface it is used on', () {
    for (final (String name, Color text, Color surface) in [
      ('white on violet', AppColors.whiteColor, AppColors.primaryColor),
      (
        'muted on violet',
        AppColors.onPrimaryMutedColor,
        AppColors.primaryColor,
      ),
      ('muted on ink', AppColors.inkMutedColor, AppColors.inkColor),
      ('ink on turmeric', AppColors.inkColor, AppColors.turmericColor),
      ('violet on tint', AppColors.primaryColor, AppColors.primaryLightColor),
      ('text on tint', AppColors.textColor, AppColors.primaryLightColor),
      ('muted on page', AppColors.mutedTextColor, AppColors.backgroundColor),
      ('disabled button', AppColors.mutedTextColor, AppColors.borderColor),
      ('danger', AppColors.dangerColor, AppColors.dangerBgColor),
      ('success', AppColors.successColor, AppColors.successBgColor),
      ('pending', AppColors.pendingColor, AppColors.pendingBgColor),
      ('muted on card', AppColors.onPrimaryMutedColor, AppColors.inkColor),
      for (final (Color background, Color color) in AppColors.tints)
        ('tint $background', color, background),
    ]) {
      expect(contrast(text, surface), greaterThanOrEqualTo(4.5), reason: name);
    }
  });
}
