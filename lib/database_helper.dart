import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase('food_app.db');
    return _database!;
  }

  Future<Database> _initDatabase(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_name TEXT NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        description TEXT NOT NULL
      )
    ''');
  }

  // Order Operations
  Future<int> insertOrder(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('orders', data);
  }

  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await instance.database;
    return await db.query('orders');
  }

  Future<int> updateOrder(Map<String, dynamic> data) async {
    final db = await instance.database;
    final id = data['id'];
    return await db.update(
      'orders',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrder(int id) async {
    final db = await instance.database;
    return await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Bookmark Operations
  Future<int> insertBookmark(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('bookmarks', data);
  }

  Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    final db = await instance.database;
    return await db.query('bookmarks');
  }

  Future<int> deleteBookmarkByName(String name) async {
    final db = await instance.database;
    return await db.delete(
      'bookmarks',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future<bool> isBookmarked(String name) async {
    final db = await instance.database;
    final results = await db.query(
      'bookmarks',
      where: 'name = ?',
      whereArgs: [name],
    );
    return results.isNotEmpty;
  }
}
