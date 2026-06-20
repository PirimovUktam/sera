import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/constants/app_text_styles.dart';

/// AppTextStyles design_spec.md dagi shrift oilalariga ishora qilishini
/// tasdiqlovchi soddagina tekshiruv. Bu test fontFamily qiymatlari
/// pubspec.yaml dagi `fonts:` blokidagi family nomlari bilan
/// mos kelishini kafolatlaydi (regressiyadan himoya).
void main() {
  group('AppTextStyles font families', () {
    test('Display stillari CormorantGaramond ga ishora qiladi', () {
      expect(AppTextStyles.displayLarge.fontFamily, 'CormorantGaramond');
      expect(AppTextStyles.displayMedium.fontFamily, 'CormorantGaramond');
      expect(AppTextStyles.displaySmall.fontFamily, 'CormorantGaramond');
    });

    test('Body/Label/Price stillari DMSans ga ishora qiladi', () {
      expect(AppTextStyles.bodyLarge.fontFamily, 'DMSans');
      expect(AppTextStyles.bodyMedium.fontFamily, 'DMSans');
      expect(AppTextStyles.bodySmall.fontFamily, 'DMSans');
      expect(AppTextStyles.labelLarge.fontFamily, 'DMSans');
      expect(AppTextStyles.labelMedium.fontFamily, 'DMSans');
      expect(AppTextStyles.priceText.fontFamily, 'DMSans');
      expect(AppTextStyles.priceOld.fontFamily, 'DMSans');
    });

    test('Weight qiymatlari spec ga mos', () {
      expect(AppTextStyles.displayLarge.fontWeight, FontWeight.w700);
      expect(AppTextStyles.priceText.fontWeight, FontWeight.w700);
      expect(AppTextStyles.bodyLarge.fontWeight, FontWeight.w400);
      expect(AppTextStyles.labelLarge.fontWeight, FontWeight.w600);
    });
  });
}
