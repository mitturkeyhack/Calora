import 'package:flutter/material.dart';

class CaloraColors {
  // Brand & Semantic Palette (Luxury Botanical Wellness)
  static const emerald = Color(0xFF0E9F6E);
  static const emeraldDark = Color(0xFF047857);
  static const emeraldGlow = Color(0xFF34D399);
  static const water = Color(0xFF0284C7);
  static const waterLight = Color(0xFF38BDF8);
  static const amber = Color(0xFFD97706);
  static const amberLight = Color(0xFFF59E0B);
  static const coral = Color(0xFFE11D48);
  static const coralLight = Color(0xFFFB7185);

  // Light Mode Surfaces
  static const lightBg = Color(0xFFF6F7F5);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurface2 = Color(0xFFEEF1ED);
  static const lightInk = Color(0xFF121815);
  static const lightInk2 = Color(0xFF56635B);
  static const lightInk3 = Color(0xFF839087);
  static const lightBorder = Color(0x14121815);

  // Dark Mode Surfaces
  static const darkBg = Color(0xFF0B0E0D);
  static const darkSurface = Color(0xFF141917);
  static const darkSurface2 = Color(0xFF1D2421);
  static const darkInk = Color(0xFFF2F5F3);
  static const darkInk2 = Color(0xFF9EACA4);
  static const darkInk3 = Color(0xFF6B7971);
  static const darkBorder = Color(0x14FFFFFF);

  // Pure OLED Run Lock
  static const oledBlack = Color(0xFF060908);
}

class CaloraTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: CaloraColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: CaloraColors.emerald,
        secondary: CaloraColors.water,
        tertiary: CaloraColors.amber,
        error: CaloraColors.coral,
        surface: CaloraColors.lightSurface,
        onSurface: CaloraColors.lightInk,
      ),
      cardTheme: CardThemeData(
        color: CaloraColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CaloraColors.lightBorder),
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: CaloraColors.lightInk, fontSize: 13),
        bodySmall: TextStyle(color: CaloraColors.lightInk2, fontSize: 12),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CaloraColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: CaloraColors.emeraldGlow,
        secondary: CaloraColors.waterLight,
        tertiary: CaloraColors.amberLight,
        error: CaloraColors.coralLight,
        surface: CaloraColors.darkSurface,
        onSurface: CaloraColors.darkInk,
      ),
      cardTheme: CardThemeData(
        color: CaloraColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CaloraColors.darkBorder),
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: CaloraColors.darkInk, fontSize: 13),
        bodySmall: TextStyle(color: CaloraColors.darkInk2, fontSize: 12),
      ),
    );
  }
}

extension CaloraContextColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cBg => isDark ? CaloraColors.darkBg : CaloraColors.lightBg;
  Color get cSurface => isDark ? CaloraColors.darkSurface : CaloraColors.lightSurface;
  Color get cSurface2 => isDark ? CaloraColors.darkSurface2 : CaloraColors.lightSurface2;
  Color get cInk => isDark ? CaloraColors.darkInk : CaloraColors.lightInk;
  Color get cInk2 => isDark ? CaloraColors.darkInk2 : CaloraColors.lightInk2;
  Color get cInk3 => isDark ? CaloraColors.darkInk3 : CaloraColors.lightInk3;
  Color get cBorder => isDark ? CaloraColors.darkBorder : CaloraColors.lightBorder;
  Color get cEmerald => isDark ? CaloraColors.emeraldGlow : CaloraColors.emerald;
  Color get cEmeraldSoft => isDark ? const Color(0x2834D399) : const Color(0x1C0E9F6E);
  Color get cWater => isDark ? CaloraColors.waterLight : CaloraColors.water;
  Color get cWaterSoft => isDark ? const Color(0x2638BDF8) : const Color(0x1C0284C7);
  Color get cAmber => isDark ? CaloraColors.amberLight : CaloraColors.amber;
  Color get cAmberSoft => isDark ? const Color(0x26F59E0B) : const Color(0x1FD97706);
  Color get cCoral => isDark ? CaloraColors.coralLight : CaloraColors.coral;
}
