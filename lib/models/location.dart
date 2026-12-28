// ============================================================
// 文件路径: lib/models/location.dart
// 功能说明: 存放位置数据模型，对应 locations 表
// 备注: 三级树结构 (房间→柜体→格子)
// ============================================================

class Location {
  final int? id;
  final String name;
  final int? parentId; // null 表示顶层（房间）
  final int level; // 1: 房间, 2: 柜体, 3: 格子
  final int sort;

  Location({
    this.id,
    required this.name,
    this.parentId,
    required this.level,
    this.sort = 0,
  });

  factory Location.fromMap(Map<String, dynamic> map) {
    return Location(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      parentId: map['parent_id'] as int?,
      level: map['level'] as int? ?? 1,
      sort: map['sort'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'parent_id': parentId,
      'level': level,
      'sort': sort,
    };
  }

  Location copyWith({
    int? id,
    String? name,
    int? parentId,
    int? level,
    int? sort,
  }) {
    return Location(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      sort: sort ?? this.sort,
    );
  }
}
