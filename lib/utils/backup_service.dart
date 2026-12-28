// ============================================================
// 文件路径: lib/utils/backup_service.dart
// 功能说明: 数据导出 / 导入 / 清理存储
//   纯本地实现，不依赖任何网络与额外插件：
//   - 导出：把三张表写成 JSON 文件到应用文档目录
//   - 导入：读取该 JSON 覆盖现有数据
//   - 清理：清空三张表并删除图片目录
// ============================================================

import 'dart:convert';
import 'dart:io';

import 'package:home_stocker/db/db_helper.dart';
import 'package:path_provider/path_provider.dart';

class BackupService {
  static const String fileName = 'home_stocker_backup.json';

  /// 备份文件完整路径
  static Future<String> _backupPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/$fileName';
  }

  /// 导出全部数据，返回文件路径
  static Future<String> exportAll() async {
    final path = await _backupPath();
    final db = await DbHelper.instance.database;
    final items = await db.query('items');
    final categories = await db.query('categories');
    final locations = await db.query('locations');

    final payload = <String, dynamic>{
      'version': 1,
      'exportTime': DateTime.now().toIso8601String(),
      'items': items,
      'categories': categories,
      'locations': locations,
    };

    await File(path).writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    return path;
  }

  /// 备份文件是否存在
  static Future<bool> backupExists() async {
    return File(await _backupPath()).exists();
  }

  /// 从备份恢复（覆盖现有数据），返回导入的物品数量
  static Future<int> importAll() async {
    final path = await _backupPath();
    final file = File(path);
    if (!await file.exists()) {
      throw Exception('备份文件不存在');
    }

    final data =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final db = await DbHelper.instance.database;

    await db.transaction((txn) async {
      await txn.delete('items');
      await txn.delete('categories');
      await txn.delete('locations');

      for (final row in (data['categories'] as List? ?? const [])) {
        await txn.insert('categories', Map<String, dynamic>.from(row as Map));
      }
      for (final row in (data['locations'] as List? ?? const [])) {
        await txn.insert('locations', Map<String, dynamic>.from(row as Map));
      }
      for (final row in (data['items'] as List? ?? const [])) {
        await txn.insert('items', Map<String, dynamic>.from(row as Map));
      }
    });

    return (data['items'] as List? ?? const []).length;
  }

  /// 清理存储：清空所有业务数据 + 删除图片目录
  static Future<void> clearAll() async {
    final db = await DbHelper.instance.database;
    await db.transaction((txn) async {
      await txn.delete('items');
      await txn.delete('categories');
      await txn.delete('locations');
    });

    final dir = await getApplicationDocumentsDirectory();
    final imgDir = Directory('${dir.path}/images');
    if (await imgDir.exists()) {
      await imgDir.delete(recursive: true);
    }
  }

  /// 统计当前数据量（供清理前提示）
  static Future<Map<String, int>> stats() async {
    final db = await DbHelper.instance.database;
    Future<int> count(String table) async {
      final r = await db.rawQuery('SELECT COUNT(*) FROM $table');
      return (r.first.values.first as int?) ?? 0;
    }

    return {
      'items': await count('items'),
      'categories': await count('categories'),
      'locations': await count('locations'),
    };
  }
}
