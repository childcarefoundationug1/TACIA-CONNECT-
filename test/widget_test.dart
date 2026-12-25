import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tacia_connect/core/brand.dart';

void main() {
  group('TACIA brand system', () {
    test('brand palette remains consistent', () {
      expect(Brand.background, const Color(0xFF08070D));
      expect(Brand.purple, const Color(0xFF7651A8));
      expect(Brand.purpleBright, const Color(0xFF9270C5));
      expect(Brand.deepPurple, const Color(0xFF211632));
      expect(Brand.red, const Color(0xFFB84B61));
    });

    test('theme uses Material 3 and TACIA colours', () {
      final theme = Brand.theme();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, Brand.purpleBright);
      expect(theme.scaffoldBackgroundColor, Brand.background);
      expect(theme.brightness, Brightness.dark);
    });
  });
}
