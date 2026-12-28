// ============================================================
// 文件路径: lib/db/item_dao.dart
// 功能说明: items 表的 CRUD 及联表查询
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:home_stocker/db/db_helper.dart';
import 'package:home_stocker/models/item.dart';

class ItemDao {
  final _db = DbHelper.instance.database;

  Future<int> insert(Item item) async {
    final db = await _db;
    return await db.insert('items', item.toMap());
  }

  Future<int> update(Item item) async {
    final db = await _db;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future<Item?> getById(int id) async {
    final db = await _db;
    final list = await db.query('items', where: 'id = ?', whereArgs: [id]);
    return list.isEmpty ? null : Item.fromMap(list.first);
  }

  /// 获取全部，可筛选
  Future<List<Item>> getAll({
    String? keyword,
    int? categoryId,
    int? locationId,
    int? expiringLevel,
  }) async {
    final db = await _db;
    String where = 'status = 0';
    List<dynamic> args = [];

    if (keyword != null && keyword.isNotEmpty) {
      where += ' AND (name LIKE ? OR remark LIKE ? OR tags LIKE ?)';
      final kw = '%$keyword%';
      args.addAll([kw, kw, kw]);
    }
    if (categoryId != null) {
      where += ' AND category_id = ?';
      args.add(categoryId);
    }
    if (locationId != null) {
      where += ' AND location_id = ?';
      args.add(locationId);
    }

    final list = await db.query(
      'items',
      where: where,
      whereArgs: args,
      orderBy: 'create_time DESC',
    );
    var result = list.map((m) => Item.fromMap(m)).toList();

    if (expiringLevel != null) {
      if (expiringLevel == -1) {
        result = result.where((i) => i.status == 0 || i.status == 1).toList();
      } else {
        result = result.where((i) => i.expiringLevel == expiringLevel).toList();
      }
    }
    return result;
  }

  /// 临期专区
  Future<List<Item>> getExpiring() async {
    final all = await getAll();
    return all.where((i) => i.expiringLevel > 0).toList()
      ..sort((a, b) {
        final da = a.daysLeft ?? 99999;
        final dbV = b.daysLeft ?? 99999;
        return da.compareTo(dbV);
      });
  }

  /// 按房间分组
  Future<Map<String, List<Item>>> getGroupedByRoom() async {
    final db = await _db;
    final all = await getAll();

    final rooms = await db.query(
      'locations',
      where: 'level = 1',
      orderBy: 'sort ASC',
    );

    final result = <String, List<Item>>{};
    for (final room in rooms) {
      result[room['name'] as String] = [];
    }

    for (final item in all) {
      if (item.locationId == null) {
        result['uncategorized'] ??= [];
        result['uncategorized']!.add(item);
        continue;
      }
      final roomName = await _findRoomName(db, item.locationId!);
      result[roomName] ??= [];
      result[roomName]!.add(item);
    }
    return result;
  }

  /// 向上递归找房间名
  Future<String> _findRoomName(Database db, int locId) async {
    int current = locId;
    while (true) {
      final rows = await db.query(
        'locations',
        where: 'id = ?',
        whereArgs: [current],
      );
      if (rows.isEmpty) return 'uncategorized';
      final row = rows.first;
      if (row['level'] == 1) return row['name'] as String;
      final parentId = row['parent_id'] as int?;
      if (parentId == null) return row['name'] as String;
      current = parentId;
    }
  }

  /// 更新状态（标记已用完）
  Future<int> updateStatus(int id, int status) async {
    final db = await _db;
    return await db.update(
      'items',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 临期统计
  Future<Map<String, int>> getExpiringStats() async {
    final all = await getAll();
    int expired = 0, within7 = 0, within30 = 0;
    for (final i in all) {
      switch (i.expiringLevel) {
        case 3:
          expired++;
          break;
        case 2:
          within7++;
          break;
        case 1:
          within30++;
          break;
      }
    }
    return {'expired': expired, 'within7': within7, 'within30': within30};
  }
}
