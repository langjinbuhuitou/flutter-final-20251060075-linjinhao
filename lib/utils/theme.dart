// ============================================================
// 文件路径: lib/utils/theme.dart
// 功能说明: 主题配置（参考图片视觉规范修正版）
// 主色: 柔和翡翠绿 #22c55e
// 卡片圆角: 16px
// ============================================================

import 'package:flutter/material.dart';

/// AppTheme 主主题类（包含所有颜色/圆角常量 + 两个 ThemeData）
class AppTheme {
  AppTheme._();

  // ===== 主色系（可变，支持设置页切换主题色） =====
  static Color colorPrimary = const Color(0xFF22C55E);
  static Color colorPrimaryContainer = const Color(0xFFBBF7D0);
  static const Color colorOnPrimaryContainer = Color(0xFF064E3B);

  /// 应用主色：同步更新主色与派生的浅色容器色
  static void applyPrimaryColor(Color color) {
    colorPrimary = color;
    colorPrimaryContainer = Color.alphaBlend(
      color.withValues(alpha: 0.22),
      Colors.white,
    );
  }

  // ===== 强调色 =====
  static const Color colorAccent = Color(0xFFF97316);

  // ===== 临期三级预警 =====
  static const Color colorExpired = Color(0xFFEF4444);
  static const Color colorExpiring7 = Color(0xFFF97316);
  static const Color colorExpiring30 = Color(0xFFEAB308);
  static const Color colorSafe = Color(0xFF22C55E);

  // ===== 背景色 =====
  static const Color colorBgLight = Color(0xFFF8FAFC);
  static const Color colorCard = Color(0xFFFFFFFF);

  // ===== 圆角 =====
  static const double radiusCard = 16.0;
  static const double radiusSearch = 20.0;
  static const double radiusButton = 14.0;
  static const double radiusThumb = 12.0;

  // ===== 浅色主题 =====
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colorPrimary,
      brightness: Brightness.light,
      primary: colorPrimary,
      primaryContainer: colorPrimaryContainer,
      surface: colorBgLight,
    ),
    scaffoldBackgroundColor: colorBgLight,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colorCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusCard),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStateProperty.all(colorCard),
      elevation: WidgetStateProperty.all(0),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSearch),
        ),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: colorCard,
      elevation: 0,
      selectedItemColor: colorPrimary,
      unselectedItemColor: Color(0xFF94A3B8),
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE2E8F0),
      thickness: 1,
      space: 1,
    ),
  );

  // ===== 深色主题 =====
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colorPrimary,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusCard),
      ),
    ),
  );
}
