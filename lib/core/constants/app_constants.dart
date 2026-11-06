import 'package:flutter/material.dart';

/// Seed data for the pre-defined expense categories.
class CategorySeed {
  final String name;
  final IconData icon;
  final Color color;
  final int sortOrder;

  const CategorySeed({
    required this.name,
    required this.icon,
    required this.color,
    required this.sortOrder,
  });
}

/// A user-selectable currency.
class Currency {
  final String code;
  final String symbol;
  final String nameEn;
  final String nameAr;

  const Currency({
    required this.code,
    required this.symbol,
    required this.nameEn,
    required this.nameAr,
  });

  static const usd = Currency(
    code: 'USD',
    symbol: r'$',
    nameEn: 'US Dollar',
    nameAr: 'دولار أمريكي',
  );
  static const sar = Currency(
    code: 'SAR',
    symbol: 'ر.س',
    nameEn: 'Saudi Riyal',
    nameAr: 'ريال سعودي',
  );
  static const yer = Currency(
    code: 'YER',
    symbol: 'ر.ي',
    nameEn: 'Yemeni Rial',
    nameAr: 'ريال يمني',
  );

  static const List<Currency> all = [usd, sar, yer];

  static Currency fromCode(String? code) => all.firstWhere(
        (c) => c.code == code,
        orElse: () => yer,
      );
}

class AppConstants {
  AppConstants._();

  /// Default currency used until the user changes it in Settings.
  static const String defaultCurrencyCode = 'YER';

  /// Keys used in the settings table.
  static const String settingCurrency = 'currency';
  static const String settingThemeMode = 'theme_mode';

  /// Pre-defined categories with modern icons and distinct colors.
  static const List<CategorySeed> defaultCategories = [
    CategorySeed(
      name: 'مأكولات',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF57C00), // orange
      sortOrder: 0,
    ),
    CategorySeed(
      name: 'مواصلات',
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF1976D2), // blue
      sortOrder: 1,
    ),
    CategorySeed(
      name: 'فواتير',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFE53935), // red
      sortOrder: 2,
    ),
    CategorySeed(
      name: 'تسوق',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFF8E24AA), // purple
      sortOrder: 3,
    ),
    CategorySeed(
      name: 'صحة',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF43A047), // green
      sortOrder: 4,
    ),
    CategorySeed(
      name: 'أخرى',
      icon: Icons.category_rounded,
      color: Color(0xFF607D8B), // blue-grey
      sortOrder: 5,
    ),
  ];

  /// Color palette offered when creating a custom category.
  static const List<Color> paletteColors = [
    Color(0xFFF57C00),
    Color(0xFF1976D2),
    Color(0xFFE53935),
    Color(0xFF8E24AA),
    Color(0xFF43A047),
    Color(0xFF00897B),
    Color(0xFF5E35B1),
    Color(0xFFD81B60),
    Color(0xFF6D4C41),
    Color(0xFF607D8B),
  ];

  /// Icons offered when creating a custom category.
  static const List<IconData> paletteIcons = [
    Icons.restaurant_rounded,
    Icons.directions_bus_rounded,
    Icons.receipt_long_rounded,
    Icons.shopping_bag_rounded,
    Icons.medical_services_rounded,
    Icons.category_rounded,
    Icons.home_rounded,
    Icons.school_rounded,
    Icons.sports_esports_rounded,
    Icons.pets_rounded,
    Icons.flight_rounded,
    Icons.card_giftcard_rounded,
    Icons.phone_android_rounded,
    Icons.local_cafe_rounded,
    Icons.savings_rounded,
    Icons.fitness_center_rounded,
  ];

  /// Resolves a stored icon code point back to its const [IconData].
  ///
  /// Icons are persisted by code point, so they are resolved through the
  /// const palette rather than constructing `IconData` dynamically. Dynamic
  /// `IconData(...)` construction breaks icon tree-shaking in release builds.
  static IconData iconForCodePoint(int codePoint) {
    for (final icon in paletteIcons) {
      if (icon.codePoint == codePoint) return icon;
    }
    for (final seed in defaultCategories) {
      if (seed.icon.codePoint == codePoint) return seed.icon;
    }
    return Icons.category_rounded;
  }
}
