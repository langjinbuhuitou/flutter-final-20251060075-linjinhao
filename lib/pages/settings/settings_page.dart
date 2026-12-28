// ============================================================
// 文件路径: lib/pages/settings/settings_page.dart
// 功能说明: 设置页 - 提醒设置加提前7天/30天开关
// ============================================================

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/providers/category_provider.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/providers/location_provider.dart';
import 'package:home_stocker/providers/settings_provider.dart';
import 'package:home_stocker/utils/backup_service.dart';
import 'package:home_stocker/utils/notification_helper.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final List<Color> _themeColors = const [
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFFF97316),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final s = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.t('settingsTitle') ?? '设置')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // ===== 卡片 1: 提醒设置 =====
          _buildCard([
            // 总开关
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('notifyDaily') ?? '每日汇总提醒'),
              subtitle: Text(l10n?.t('notifyDailyDesc', args: {
                    'time':
                        '${s.notifyHour.toString().padLeft(2, '0')}:${s.notifyMinute.toString().padLeft(2, '0')}'
                  }) ??
                  ''),
              value: s.dailyNotifyEnabled,
              onChanged: s.setDailyNotifyEnabled,
              activeColor: AppTheme.colorPrimary,
            ),
            const Divider(height: 1),
            // 提醒时间
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('notifyTime') ?? '提醒时间'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${s.notifyHour.toString().padLeft(2,'0')}:${s.notifyMinute.toString().padLeft(2,'0')}',
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
              onTap: _pickTime,
            ),
            const Divider(height: 1),
            // 提前 30 天
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('notify30') ?? '提前 30 天提醒'),
              subtitle: Text(l10n?.t('notify30Desc') ?? ''),
              value: s.notify30Days,
              onChanged: s.setNotify30Days,
              activeColor: AppTheme.colorPrimary,
            ),
            const Divider(height: 1),
            // 提前 7 天
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('notify7') ?? '提前 7 天提醒'),
              subtitle: Text(l10n?.t('notify7Desc') ?? ''),
              value: s.notify7Days,
              onChanged: s.setNotify7Days,
              activeColor: AppTheme.colorPrimary,
            ),
          ]),
          const SizedBox(height: 12),

          // ===== 卡片 2: 外观 =====
          _buildCard([
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('darkMode') ?? '深色模式'),
              value: s.themeMode == AppThemeMode.dark,
              onChanged: (v) => s.setTheme(v ? AppThemeMode.dark : AppThemeMode.light),
              activeColor: AppTheme.colorPrimary,
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(l10n?.t('themeColor') ?? '主题色',
                      style: const TextStyle(fontSize: 15)),
                  const Spacer(),
                  ...List.generate(_themeColors.length, (i) {
                    final selected =
                        _themeColors[i].toARGB32() == s.primaryColorValue;
                    return Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: GestureDetector(
                        onTap: () => context
                            .read<SettingsProvider>()
                            .setPrimaryColor(_themeColors[i].toARGB32()),
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: _themeColors[i],
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(color: _themeColors[i], width: 3)
                                : null,
                          ),
                          child: selected
                              ? Icon(Icons.check, size: 14, color: Colors.white.withValues(alpha: 0.9))
                              : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n?.t('settingsLanguage') ?? '语言'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_langLabel(s.language), style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
              onTap: _showLanguagePicker,
            ),
          ]),
          const SizedBox(height: 12),

          // ===== 卡片 3: 数据管理（导出 / 导入 / 清理） =====
          _buildCard([
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.upload_file_outlined,
                  color: AppTheme.colorPrimary),
              title: Text(l10n?.t('dataExport') ?? '导出数据'),
              subtitle: Text(l10n?.t('dataExportDesc') ?? '将全部物品导出为备份文件'),
              trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
              onTap: _doExport,
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.download_outlined,
                  color: AppTheme.colorPrimary),
              title: Text(l10n?.t('dataImport') ?? '导入数据'),
              subtitle: Text(l10n?.t('dataImportDesc') ?? '从备份文件恢复数据'),
              trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
              onTap: _doImport,
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cleaning_services_outlined,
                  color: Colors.red),
              title: Text(l10n?.t('dataClear') ?? '清理存储',
                  style: const TextStyle(color: Colors.red)),
              subtitle: Text(l10n?.t('dataClearDesc') ?? '清空所有数据与图片'),
              trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
              onTap: _doClear,
            ),
          ]),
          const SizedBox(height: 12),

          // ===== 卡片 4: 关于 =====
          _buildCard([
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline, color: AppTheme.colorPrimary),
              title: Text(l10n?.t('settingsAbout') ?? '关于 Home Stocker'),
              trailing: Text('v1.0.0', style: TextStyle(color: Colors.grey[500])),
            ),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6, offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  String _langLabel(AppLanguage lang) {
    final l10n = AppLocalization.of(context);
    return switch (lang) {
      AppLanguage.system => l10n?.t('settingsLanguageSystem') ?? '跟随系统',
      AppLanguage.zh => l10n?.t('settingsLanguageZh') ?? '简体中文',
      AppLanguage.en => l10n?.t('settingsLanguageEn') ?? 'English',
      AppLanguage.ar => l10n?.t('settingsLanguageAr') ?? 'العربية',
    };
  }

  Future<void> _pickTime() async {
    final s = context.read<SettingsProvider>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.notifyHour, minute: s.notifyMinute),
    );
    if (picked != null) {
      s.setNotifyTime(picked.hour, picked.minute);
      await NotificationHelper.instance.scheduleDailySummary(
        hour: picked.hour, minute: picked.minute,
      );
    }
  }

  Future<void> _showLanguagePicker() async {
    final l10n = AppLocalization.of(context);
    final s = context.read<SettingsProvider>();
    final picked = await showDialog<AppLanguage>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(l10n?.t('settingsLanguage') ?? '语言'),
        children: AppLanguage.values.map((lang) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, lang),
            child: Text(_langLabel(lang)),
          );
        }).toList(),
      ),
    );
    if (picked != null) s.setLanguage(picked);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// 刷新全部 Provider，让界面数据同步
  Future<void> _refreshAll() async {
    if (!mounted) return;
    await context.read<ItemProvider>().fetchAll();
    await context.read<CategoryProvider>().fetchAll();
    await context.read<LocationProvider>().fetchAll();
  }

  // ===== 导出数据 =====
  Future<void> _doExport() async {
    final l10n = AppLocalization.of(context);
    try {
      final path = await BackupService.exportAll();
      if (!mounted) return;
      _toast((l10n?.t('dataExportSuccess') ?? '导出成功：') + path);
    } catch (e) {
      if (!mounted) return;
      _toast((l10n?.t('dataExportFail') ?? '导出失败：') + '$e');
    }
  }

  // ===== 导入数据 =====
  Future<void> _doImport() async {
    final l10n = AppLocalization.of(context);
    final exists = await BackupService.backupExists();
    if (!mounted) return;
    if (!exists) {
      _toast(l10n?.t('dataImportNoFile') ?? '未找到备份文件，请先导出');
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n?.t('dataImport') ?? '导入数据'),
        content: Text(l10n?.t('dataImportConfirm') ??
            '导入会覆盖当前全部数据，确定继续吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n?.t('cancel') ?? '取消')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n?.t('confirm') ?? '确定')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final count = await BackupService.importAll();
      await _refreshAll();
      if (!mounted) return;
      _toast(l10n?.t('dataImportSuccess', args: {'count': '$count'}) ??
          '导入成功，共 $count 件物品');
    } catch (e) {
      if (!mounted) return;
      _toast((l10n?.t('dataImportFail') ?? '导入失败：') + '$e');
    }
  }

  // ===== 清理存储 =====
  Future<void> _doClear() async {
    final l10n = AppLocalization.of(context);
    final s = await BackupService.stats();
    if (!mounted) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n?.t('dataClear') ?? '清理存储'),
        content: Text(
          l10n?.t('dataClearConfirm', args: {
                'items': '${s['items']}',
                'locations': '${s['locations']}',
              }) ??
              '将删除 ${s['items']} 件物品、${s['locations']} 个位置及全部图片，且不可恢复。',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n?.t('cancel') ?? '取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n?.t('dataClearAction') ?? '确认清理'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await BackupService.clearAll();
    await _refreshAll();
    if (!mounted) return;
    _toast(l10n?.t('dataClearSuccess') ?? '已清理全部数据');
  }
}
