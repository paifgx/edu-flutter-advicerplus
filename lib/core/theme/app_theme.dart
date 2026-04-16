import 'package:flutter/material.dart';

/// Zentrale Theme-Definitionen.
///
/// Lebt in `core/`, weil Theme querschnittliche Infrastruktur ist und
/// nicht zu einem einzelnen Feature gehört.
abstract final class AppTheme {
  static const Color _seed = Color(0xFF0D7377);

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light),
      appBarTheme: const AppBarTheme(centerTitle: true),
      navigationBarTheme: const NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
      appBarTheme: const AppBarTheme(centerTitle: true),
      navigationBarTheme: const NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
