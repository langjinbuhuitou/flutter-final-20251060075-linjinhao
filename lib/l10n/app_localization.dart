// ============================================================
// 文件路径: lib/l10n/app_localization.dart
// 功能说明: 官方 ARB 方案的运行时加载实现
//           - 使用 rootBundle 加载 assets/l10n/app_<lang>.arb
//           - jsonDecode 解析为键值对，t() 支持 {arg} 占位符替换
//           - 支持 简中 / English / العربية 三种语言
//           - 阿拉伯语自动 RTL（由 MaterialApp + GlobalWidgetsLocalizations 处理）
// 对应知识点: 《Flutter实战》第18章 国际化
// ============================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';

/// 支持的语言枚举
enum AppLanguage { system, zh, en, ar }

/// 语言枚举 → Locale 映射
extension AppLanguageX on AppLanguage {
  Locale? toLocale() {
    switch (this) {
      case AppLanguage.zh:
        return const Locale('zh');
      case AppLanguage.en:
        return const Locale('en');
      case AppLanguage.ar:
        return const Locale('ar');
      case AppLanguage.system:
        return null; // null = 跟随系统
    }
  }
}

/// 本地化工具类：从 ARB 资源加载真实译文
class AppLocalization {
  AppLocalization(this.locale);

  final Locale locale;

  /// 当前语言的键值对
  Map<String, String> _translations = {};

  static AppLocalization? of(BuildContext context) {
    return Localizations.of<AppLocalization>(context, AppLocalization);
  }

  /// 从 assets 加载 ARB
  Future<void> load() async {
    final code = locale.languageCode;
    try {
      final raw = await rootBundle.loadString('assets/l10n/app_$code.arb');
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      _translations = {
        for (final e in json.entries)
          // 过滤 @ 开头的元数据键，只保留字符串词条
          if (!e.key.startsWith('@') && e.value is String)
            e.key: e.value as String,
      };
    } catch (_) {
      // 加载失败时退回中文，保证界面不出现 key
      try {
        final raw = await rootBundle.loadString('assets/l10n/app_zh.arb');
        final Map<String, dynamic> json =
            jsonDecode(raw) as Map<String, dynamic>;
        _translations = {
          for (final e in json.entries)
            if (!e.key.startsWith('@') && e.value is String)
              e.key: e.value as String,
        };
      } catch (_) {
        _translations = {};
      }
    }
  }

  /// 取译文；支持 {name} 形式的参数替换
  String t(String key, {Map<String, String>? args}) {
    String result = _translations[key] ?? key;
    if (args != null) {
      args.forEach((k, v) {
        result = result.replaceAll('{$k}', v);
      });
    }
    return result;
  }

  static const LocalizationsDelegate<AppLocalization> delegate =
      _AppLocalizationDelegate();

  static const List<Locale> supportedLocales = [
    Locale('zh'),
    Locale('en'),
    Locale('ar'),
  ];

  static List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}

class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const _AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['zh', 'en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalization> load(Locale locale) async {
    final localization = AppLocalization(locale);
    await localization.load();
    return localization;
  }

  @override
  bool shouldReload(_AppLocalizationDelegate old) => false;
}

/// 全局便捷访问器
class L10n {
  static String t(BuildContext context, String key,
      {Map<String, String>? args}) {
    return AppLocalization.of(context)?.t(key, args: args) ?? key;
  }
}

/// BuildContext 扩展：翻译「系统内置」名称
/// - 数据库里内置分类/位置存的是 i18n key（如 categoryFood / roomLiving）
/// - 有对应词条则翻译；用户自定义名称查不到词条，原样返回
extension L10nNameX on BuildContext {
  String tr(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return AppLocalization.of(this)?.t(raw) ?? raw;
  }
}
