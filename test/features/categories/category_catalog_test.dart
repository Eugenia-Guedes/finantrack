import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/presentation/utils/category_catalog.dart';

void main() {
  group('CategoryCatalog - Icons', () {
    test('contains 48 icon options', () {
      expect(CategoryCatalog.icons, hasLength(48));
    });

    test('contains unique icon identifiers', () {
      final ids = CategoryCatalog.icons.map((option) => option.id).toSet();

      expect(ids.length, CategoryCatalog.icons.length);
    });

    test('contains default icon', () {
      expect(CategoryCatalog.containsIcon(CategoryCatalog.defaultIcon), isTrue);
    });

    test('resolves known icon', () {
      expect(CategoryCatalog.iconFor('restaurant'), Icons.restaurant);
    });

    test('normalizes icon identifier', () {
      expect(CategoryCatalog.iconFor('  RESTAURANT  '), Icons.restaurant);
    });

    test('uses fallback for unknown icon', () {
      expect(CategoryCatalog.iconFor('unknown_icon'), Icons.category);
    });

    test('uses fallback for empty icon', () {
      expect(CategoryCatalog.iconFor(''), Icons.category);
    });

    test('returns localized icon label', () {
      expect(CategoryCatalog.iconLabel('restaurant'), 'Alimentação');
    });

    test('returns fallback icon label', () {
      expect(CategoryCatalog.iconLabel('unknown'), 'Categoria');
    });

    test('contains every default database icon', () {
      const defaultIcons = [
        'wallet',
        'work',
        'trending_up',
        'shopping_bag',
        'card_giftcard',
        'add_circle',
        'home',
        'restaurant',
        'directions_car',
        'favorite',
        'school',
        'sports_esports',
        'shopping_cart',
        'subscriptions',
        'receipt_long',
        'account_balance',
        'flight',
        'remove_circle',
      ];

      for (final icon in defaultIcons) {
        expect(
          CategoryCatalog.containsIcon(icon),
          isTrue,
          reason: 'Missing default icon: $icon',
        );
      }
    });

    test('all icon identifiers are valid', () {
      final pattern = RegExp(r'^[a-z][a-z0-9_]*$');

      for (final option in CategoryCatalog.icons) {
        expect(pattern.hasMatch(option.id), isTrue);
        expect(option.id.length, lessThanOrEqualTo(50));
      }
    });
  });

  group('CategoryCatalog - Colors', () {
    test('contains 24 color options', () {
      expect(CategoryCatalog.colors, hasLength(24));
    });

    test('contains unique colors', () {
      final colors = CategoryCatalog.colors.map((option) => option.hex).toSet();

      expect(colors.length, CategoryCatalog.colors.length);
    });

    test('contains default color', () {
      expect(
        CategoryCatalog.containsColor(CategoryCatalog.defaultColor),
        isTrue,
      );
    });

    test('converts hexadecimal color', () {
      expect(CategoryCatalog.colorFor('#3B82F6'), const Color(0xFF3B82F6));
    });

    test('supports lowercase colors', () {
      expect(CategoryCatalog.colorFor('#3b82f6'), const Color(0xFF3B82F6));
    });

    test('supports surrounding whitespace', () {
      expect(CategoryCatalog.colorFor('  #3B82F6  '), const Color(0xFF3B82F6));
    });

    test('supports valid custom color', () {
      expect(CategoryCatalog.colorFor('#123456'), const Color(0xFF123456));
    });

    test('uses fallback for invalid color', () {
      expect(CategoryCatalog.colorFor('red'), const Color(0xFF059669));
    });

    test('uses fallback for empty color', () {
      expect(CategoryCatalog.colorFor(''), const Color(0xFF059669));
    });

    test('rejects invalid hexadecimal characters', () {
      expect(CategoryCatalog.colorFor('#ZZZZZZ'), const Color(0xFF059669));
    });

    test('rejects eight digit hexadecimal color', () {
      expect(CategoryCatalog.colorFor('#FF123456'), const Color(0xFF059669));
    });

    test('returns localized color label', () {
      expect(CategoryCatalog.colorLabel('#3b82f6'), 'Azul');
    });

    test('returns label for custom color', () {
      expect(CategoryCatalog.colorLabel('#123456'), 'Cor personalizada');
    });

    test('all catalog colors have valid format', () {
      final pattern = RegExp(r'^#[0-9A-F]{6}$');

      for (final option in CategoryCatalog.colors) {
        expect(pattern.hasMatch(option.hex), isTrue);
      }
    });

    test('contains every default database color', () {
      const defaultColors = [
        '#10B981',
        '#059669',
        '#14B8A6',
        '#22C55E',
        '#84CC16',
        '#64748B',
        '#3B82F6',
        '#F59E0B',
        '#EF4444',
        '#8B5CF6',
        '#EC4899',
        '#F97316',
        '#06B6D4',
        '#6366F1',
        '#94A3B8',
      ];

      for (final color in defaultColors) {
        expect(
          CategoryCatalog.containsColor(color),
          isTrue,
          reason: 'Missing default color: $color',
        );
      }
    });
  });
}
