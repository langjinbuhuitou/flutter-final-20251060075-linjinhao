// ============================================================
// 文件路径: lib/providers/location_provider.dart
// 功能说明: 位置状态管理（三级树）
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:home_stocker/db/location_dao.dart';
import 'package:home_stocker/models/location.dart';

class LocationProvider extends ChangeNotifier {
  final LocationDao _dao = LocationDao();

  List<Location> _locations = [];
  List<Location> get locations => _locations;

  Future<void> fetchAll() async {
    _locations = await _dao.getAll();
    notifyListeners();
  }

  Future<int> add(Location location) async {
    final id = await _dao.insert(location);
    await fetchAll();
    return id;
  }

  Future<int> update(Location location) async {
    final result = await _dao.update(location);
    await fetchAll();
    return result;
  }

  Future<int> delete(int id) async {
    final result = await _dao.delete(id);
    await fetchAll();
    return result;
  }

  /// 按 level 分组
  List<Location> getRooms() => _locations.where((l) => l.level == 1).toList();
  List<Location> getCabinets(int roomId) =>
      _locations.where((l) => l.level == 2 && l.parentId == roomId).toList();
  List<Location> getShelves(int cabinetId) =>
      _locations.where((l) => l.level == 3 && l.parentId == cabinetId).toList();
}
