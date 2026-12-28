// ============================================================
// 文件路径: lib/models/item.dart
// 功能说明: 物品数据模型，对应 items 表
// 对应知识点: 《Flutter实战》第14章 本地存储 - sqflite
// ============================================================

/// 物品状态枚举
enum ItemStatus {
  available, // 在用
  usedUp, // 已用完
}

class Item {
  final int? id;
  final String name;
  final String? imagePath;
  final int? categoryId;
  final int? locationId;
  final int? purchaseDate; // 时间戳
  final int? expireDate; // 时间戳
  final int quantity;
  final String? tags; // 逗号分隔
  final String? remark;
  final int status; // 0:available, 1:usedUp
  final int createTime;

  Item({
    this.id,
    required this.name,
    this.imagePath,
    this.categoryId,
    this.locationId,
    this.purchaseDate,
    this.expireDate,
    this.quantity = 1,
    this.tags,
    this.remark,
    this.status = 0,
    int? createTime,
  }) : createTime = createTime ?? DateTime.now().millisecondsSinceEpoch;

  /// 从数据库 Map 构造
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      categoryId: map['category_id'] as int?,
      locationId: map['location_id'] as int?,
      purchaseDate: map['purchase_date'] as int?,
      expireDate: map['expire_date'] as int?,
      quantity: map['quantity'] as int? ?? 1,
      tags: map['tags'] as String?,
      remark: map['remark'] as String?,
      status: map['status'] as int? ?? 0,
      createTime: map['create_time'] as int? ?? 0,
    );
  }

  /// 转数据库 Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image_path': imagePath,
      'category_id': categoryId,
      'location_id': locationId,
      'purchase_date': purchaseDate,
      'expire_date': expireDate,
      'quantity': quantity,
      'tags': tags,
      'remark': remark,
      'status': status,
      'create_time': createTime,
    };
  }

  Item copyWith({
    int? id,
    String? name,
    String? imagePath,
    int? categoryId,
    int? locationId,
    int? purchaseDate,
    int? expireDate,
    int? quantity,
    String? tags,
    String? remark,
    int? status,
    int? createTime,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      locationId: locationId ?? this.locationId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expireDate: expireDate ?? this.expireDate,
      quantity: quantity ?? this.quantity,
      tags: tags ?? this.tags,
      remark: remark ?? this.remark,
      status: status ?? this.status,
      createTime: createTime ?? this.createTime,
    );
  }

  /// 是否已用完
  bool get isUsedUp => status == 1;

  /// 剩余天数（expireDate 为 null 时返回 null 表示永不过期）
  int? get daysLeft {
    if (expireDate == null) return null;
    final now = DateTime.now();
    final expire = DateTime.fromMillisecondsSinceEpoch(expireDate!);
    return expire.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  /// 临期等级: 0=安全, 1=30天内, 2=7天内, 3=已过期
  int get expiringLevel {
    final d = daysLeft;
    if (d == null) return 0;
    if (d < 0) return 3;
    if (d <= 7) return 2;
    if (d <= 30) return 1;
    return 0;
  }
}
