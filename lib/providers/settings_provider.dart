// ============================================================
// 文件路径: lib/providers/settings_provider.dart
// 功能说明: 设置状态管理（新增提前7天/30天开关）
// ============================================================

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark, system }

class SettingsProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.system;
  AppThemeMode get themeMode => _themeMode;

  AppLanguage _language = AppLanguage.system;
  AppLanguage get language => _language;

  int _notifyHour = 9;
  int _notifyMinute = 0;
  int get notifyHour => _notifyHour;
  int get notifyMinute => _notifyMinute;

  /// 每日提醒开关
  bool _dailyNotifyEnabled = true;
  bool get dailyNotifyEnabled => _dailyNotifyEnabled;

  /// 提前7天提醒
  bool _notify7Days = true;
  bool get notify7Days => _notify7Days;

  /// 提前30天提醒
  bool _notify30Days = true;
  bool get notify30Days => _notify30Days;

  Set<int> _movingChecked = {};
  Set<int> get movingChecked => _movingChecked;

  /// 主题色（ARGB int），默认翡翠绿
  int _primaryColorValue = 0xFF22C55E;
  int get primaryColorValue => _primaryColorValue;
  Color get primaryColor => Color(_primaryColorValue);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = AppThemeMode.values[prefs.getInt('theme_mode') ?? 0];
    _language = AppLanguage.values[prefs.getInt('language') ?? 0];
    _notifyHour = prefs.getInt('notify_hour') ?? 9;
    _notifyMinute = prefs.getInt('notify_minute') ?? 0;
    _dailyNotifyEnabled = prefs.getBool('notify_enabled') ?? true;
    _notify7Days = prefs.getBool('notify_7days') ?? true;
    _notify30Days = prefs.getBool('notify_30days') ?? true;
    _primaryColorValue = prefs.getInt('primary_color') ?? 0xFF22C55E;
    // 启动时把持久化的主题色应用到全局主题
    AppTheme.applyPrimaryColor(Color(_primaryColorValue));
    notifyListeners();
  }

  /// 切换主题色：写全局主题 + 持久化 + 通知重建
  Future<void> setPrimaryColor(int value) async {
    _primaryColorValue = value;
    AppTheme.applyPrimaryColor(Color(value));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primary_color', value);
    notifyListeners();
  }

  Future<void> setTheme(AppThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', AppThemeMode.values.indexOf(mode));
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('language', AppLanguage.values.indexOf(lang));
    notifyListeners();
  }

  Future<void> setNotifyTime(int hour, int minute) async {
    _notifyHour = hour;
    _notifyMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notify_hour', hour);
    await prefs.setInt('notify_minute', minute);
    notifyListeners();
  }

  Future<void> setDailyNotifyEnabled(bool v) async {
    _dailyNotifyEnabled = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_enabled', v);
    notifyListeners();
  }

  Future<void> setNotify7Days(bool v) async {
    _notify7Days = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_7days', v);
    notifyListeners();
  }

  Future<void> setNotify30Days(bool v) async {
    _notify30Days = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_30days', v);
    notifyListeners();
  }

  void toggleMovingCheck(int itemId) {
    if (_movingChecked.contains(itemId)) {
      _movingChecked.remove(itemId);
    } else {
      _movingChecked.add(itemId);
    }
    notifyListeners();
  }

  void resetMovingCheck() {
    _movingChecked.clear();
    notifyListeners();
  }
}
