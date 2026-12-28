// ============================================================
// 文件路径: lib/providers/category_provider.dart
// 功能说明: 分类状态管理
// 备注: 使用 hide 避免与 Flutter Annotation.Category 冲突
// ============================================================

import 'package:flutter/foundation.dart' hide Category;
import 'package:home_stocker/db/category_dao.dart';
import 'package:home_stocker/models/category.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryDao _dao = CategoryDao();

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  Future<void> fetchAll() async {
    _categories = await _dao.getAll();
    notifyListeners();
  }

  Future<int> add(Category category) async {
    final id = await _dao.insert(category);
    await fetchAll();
    return id;
  }

  Future<int> update(Category category) async {
    final result = await _dao.update(category);
    await fetchAll();
    return result;
  }

  Future<int> delete(int id) async {
    final result = await _dao.delete(id);
    await fetchAll();
    return result;
  }
}
