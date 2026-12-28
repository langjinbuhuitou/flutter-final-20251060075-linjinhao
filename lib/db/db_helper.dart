// ============================================================
// 文件路径: lib/db/db_helper.dart
// 功能说明: sqflite 数据库辅助类，单例模式
//           负责打开数据库、建表、初始化系统内置分类/位置
// 对应知识点: 《Flutter实战》第14章 sqflite 部分
// ============================================================

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._privateConstructor();
  static final DbHelper instance = DbHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'home_stocker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onOpen: _onOpen,
    );
  }

  /// 首次建表
  Future<void> _onCreate(Database db, int version) async {
    // 物品表
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        image_path TEXT,
        category_id INTEGER,
        location_id INTEGER,
        purchase_date INTEGER,
        expire_date INTEGER,
        quantity INTEGER DEFAULT 1,
        tags TEXT,
        remark TEXT,
        status INTEGER DEFAULT 0,
        create_time INTEGER DEFAULT 0
      )
    ''');

    // 分类表
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_code INTEGER DEFAULT 0xe31b,
        sort INTEGER DEFAULT 0,
        is_system INTEGER DEFAULT 0,
        default_shelf_life INTEGER
      )
    ''');

    // 位置表
    await db.execute('''
      CREATE TABLE locations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        parent_id INTEGER,
        level INTEGER NOT NULL,
        sort INTEGER DEFAULT 0
      )
    ''');
  }

  /// 每次打开时初始化内置数据（仅在表为空时）
  Future<void> _onOpen(Database db) async {
    // 只要分类表里还有数据就不再重建，
    // 避免用户删除内置分类后重启被重新插入
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM categories'),
        ) ??
        0;
    if (count == 0) {
      await _initBuiltinData(db);
    }
  }

  /// 内置分类和默认位置
  Future<void> _initBuiltinData(Database db) async {
    // 内置分类（存 i18n key 作为 name，显示时通过 L10N 转译）
    final categories = [
      {'name': 'categoryFood', 'icon_code': 0xe532, 'sort': 0, 'is_system': 1, 'default_shelf_life': 90},
      {'name': 'categoryDrink', 'icon_code': 0xe702, 'sort': 1, 'is_system': 1, 'default_shelf_life': 180},
      {'name': 'categoryMedicine', 'icon_code': 0xe7f4, 'sort': 2, 'is_system': 1, 'default_shelf_life': 365},
      {'name': 'categoryCosmetic', 'icon_code': 0xe4d1, 'sort': 3, 'is_system': 1, 'default_shelf_life': 730},
      {'name': 'categoryCleaning', 'icon_code': 0xe73d, 'sort': 4, 'is_system': 1, 'default_shelf_life': 730},
      {'name': 'categoryTool', 'icon_code': 0xe943, 'sort': 5, 'is_system': 1, 'default_shelf_life': null},
      {'name': 'categoryClothing', 'icon_code': 0xe8f9, 'sort': 6, 'is_system': 1, 'default_shelf_life': null},
      {'name': 'categoryDocument', 'icon_code': 0xe065, 'sort': 7, 'is_system': 1, 'default_shelf_life': null},
      {'name': 'categoryOther', 'icon_code': 0xe31b, 'sort': 8, 'is_system': 1, 'default_shelf_life': null},
    ];
    for (final c in categories) {
      await db.insert('categories', c);
    }

    // 内置位置（房间级，三级树）
    final rooms = [
      'roomLiving', 'roomBedroom', 'roomKitchen',
      'roomBathroom', 'roomStorage', 'roomBalcony',
    ];
    for (var i = 0; i < rooms.length; i++) {
      await db.insert('locations', {
        'name': rooms[i],
        'parent_id': null,
        'level': 1,
        'sort': i,
      });
    }
  }

  /// 通用关闭
  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
