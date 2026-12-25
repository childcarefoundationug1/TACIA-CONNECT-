import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tacia_connect/core/brand.dart';

void main() {
  group('TACIA brand system', () {
    test('brand palette remains consistent', () {
      expect(Brand.purple, const Color(0xFF32106B));
      expect(Brand.deepPurple, const Color(0xFF1D0845));
      expect(Brand.red, const Color(0xFFE84150));
    });

    test('theme uses Material 3 and the TACIA primary colour', () {
      final theme = Brand.theme();
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, Brand.purple);
      expect(theme.scaffoldBackgroundColor, Brand.background);
    });
  });
}
