// ============================================================
// 文件路径: lib/providers/item_provider.dart
// 功能说明: 物品列表状态管理，负责通知 UI 刷新
// 对应知识点: 《Flutter实战》第15章 状态管理 Provider
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:home_stocker/db/item_dao.dart';
import 'package:home_stocker/models/item.dart';

class ItemProvider extends ChangeNotifier {
  final ItemDao _dao = ItemDao();

  List<Item> _items = [];
  List<Item> get items => _items;

  // 当前筛选条件
  String _keyword = '';
  int? _categoryFilter;
  int? _locationFilter;

  String get keyword => _keyword;
  int? get categoryFilter => _categoryFilter;
  int? get locationFilter => _locationFilter;

  /// 刷新全部（带筛选）
  Future<void> fetchAll() async {
    _items = await _dao.getAll(
      keyword: _keyword,
      categoryId: _categoryFilter,
      locationId: _locationFilter,
    );
    notifyListeners();
  }

  /// 设置搜索关键词
  Future<void> setKeyword(String kw) async {
    _keyword = kw;
    await fetchAll();
  }

  /// 设置分类筛选
  Future<void> setCategoryFilter(int? id) async {
    _categoryFilter = id;
    await fetchAll();
  }

  /// 设置位置筛选
  Future<void> setLocationFilter(int? id) async {
    _locationFilter = id;
    await fetchAll();
  }

  Future<int> add(Item item) async {
    final id = await _dao.insert(item);
    await fetchAll();
    return id;
  }

  Future<int> update(Item item) async {
    final result = await _dao.update(item);
    await fetchAll();
    return result;
  }

  Future<int> delete(int id) async {
    final result = await _dao.delete(id);
    await fetchAll();
    return result;
  }

  /// 临期专区数据
  List<Item> _expiring = [];
  List<Item> get expiring => _expiring;
  Future<void> fetchExpiring() async {
    _expiring = await _dao.getExpiring();
    notifyListeners();
  }

  /// 临期统计
  Map<String, int> _expiringStats = {};
  Map<String, int> get expiringStats => _expiringStats;
  Future<void> fetchExpiringStats() async {
    _expiringStats = await _dao.getExpiringStats();
    notifyListeners();
  }

  /// 搬家模式：按房间分组
  Map<String, List<Item>> _movingGroups = {};
  Map<String, List<Item>> get movingGroups => _movingGroups;
  Future<void> fetchMovingGroups() async {
    _movingGroups = await _dao.getGroupedByRoom();
    notifyListeners();
  }

  /// 清空筛选
  Future<void> clearFilters() async {
    _keyword = '';
    _categoryFilter = null;
    _locationFilter = null;
    await fetchAll();
  }
}
