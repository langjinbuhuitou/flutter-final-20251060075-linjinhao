// ============================================================
// 文件路径: lib/db/location_dao.dart
// 功能说明: locations 表的 CRUD，支持三级树查询
// ============================================================

import 'package:home_stocker/db/db_helper.dart';
import 'package:home_stocker/models/location.dart';

class LocationDao {
  final _db = DbHelper.instance.database;

  Future<int> insert(Location location) async {
    final db = await _db;
    return await db.insert('locations', location.toMap());
  }

  Future<int> update(Location location) async {
    final db = await _db;
    return await db.update(
      'locations',
      location.toMap(),
      where: 'id = ?',
      whereArgs: [location.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db;
    // 级联删除子节点
    final children = await db.query(
      'locations',
      where: 'parent_id = ?',
      whereArgs: [id],
    );
    for (final c in children) {
      await delete(c['id'] as int);
    }
    return await db.delete('locations', where: 'id = ?', whereArgs: [id]);
  }

  Future<Location?> getById(int id) async {
    final db = await _db;
    final list =
        await db.query('locations', where: 'id = ?', whereArgs: [id]);
    return list.isEmpty ? null : Location.fromMap(list.first);
  }

  /// 获取所有位置
  Future<List<Location>> getAll() async {
    final db = await _db;
    final list = await db.query(
      'locations',
      orderBy: 'level ASC, sort ASC',
    );
    return list.map((m) => Location.fromMap(m)).toList();
  }

  /// 根据 parentId 获取子节点
  Future<List<Location>> getChildren(int? parentId) async {
    final db = await _db;
    final list = await db.query(
      'locations',
      where: 'parent_id IS ?',
      whereArgs: [parentId],
      orderBy: 'sort ASC',
    );
    return list.map((m) => Location.fromMap(m)).toList();
  }
}
