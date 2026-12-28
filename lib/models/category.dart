// ============================================================
// 文件路径: lib/models/category.dart
// 功能说明: 物品分类数据模型，对应 categories 表
// 备注: 系统内置分类通过 is_system 字段区分，显示时用国际化 key
// ============================================================

class Category {
  final int? id;
  final String name; // 用户自定义分类存用户输入；系统分类存 i18n key
  final int iconCode; // Material Icon.codePoint
  final int sort;
  final int isSystem; // 0: 用户自定义, 1: 系统内置
  final int? defaultShelfLife; // 默认保质期天数，AI 识别后预填用

  Category({
    this.id,
    required this.name,
    this.iconCode = 0xe31b, // 默认 Icons.category
    this.sort = 0,
    this.isSystem = 0,
    this.defaultShelfLife,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      iconCode: map['icon_code'] as int? ?? 0xe31b,
      sort: map['sort'] as int? ?? 0,
      isSystem: map['is_system'] as int? ?? 0,
      defaultShelfLife: map['default_shelf_life'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_code': iconCode,
      'sort': sort,
      'is_system': isSystem,
      'default_shelf_life': defaultShelfLife,
    };
  }

  Category copyWith({
    int? id,
    String? name,
    int? iconCode,
    int? sort,
    int? isSystem,
    int? defaultShelfLife,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      sort: sort ?? this.sort,
      isSystem: isSystem ?? this.isSystem,
      defaultShelfLife: defaultShelfLife ?? this.defaultShelfLife,
    );
  }
}
