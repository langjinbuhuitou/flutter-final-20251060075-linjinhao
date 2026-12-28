// ============================================================
// 文件路径: lib/db/category_dao.dart
// 功能说明: categories 表的 CRUD
// ============================================================

import 'package:home_stocker/db/db_helper.dart';
import 'package:home_stocker/models/category.dart';

class CategoryDao {
  final _db = DbHelper.instance.database;

  Future<int> insert(Category category) async {
    final db = await _db;
    return await db.insert('categories', category.toMap());
  }

  Future<int> update(Category category) async {
    final db = await _db;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  /// 删除分类，同时把该分类下物品的 category_id 置空，避免脏数据
  Future<void> deleteWithItems(int id) async {
    final db = await _db;
    await db.update(
      'items',
      {'category_id': null},
      where: 'category_id = ?',
      whereArgs: [id],
    );
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<Category?> getById(int id) async {
    final db = await _db;
    final list =
        await db.query('categories', where: 'id = ?', whereArgs: [id]);
    return list.isEmpty ? null : Category.fromMap(list.first);
  }

  /// 全部分类，按 sort + is_system 排序
  Future<List<Category>> getAll() async {
    final db = await _db;
    final list = await db.query('categories', orderBy: 'is_system DESC, sort ASC');
    return list.map((m) => Category.fromMap(m)).toList();
  }
}
