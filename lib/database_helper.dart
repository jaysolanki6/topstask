import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('food_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Orders Table for Task 4 and Section D
    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_name TEXT NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');

    // Bookmarks Table for Section C
    await db.execute('''
      CREATE TABLE bookmarks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        description TEXT NOT NULL
      )
    ''');
  }

  // --- Order Methods ---
  Future<int> insertOrder(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert('orders', row);
  }

  Future<List<Map<String, dynamic>>> queryAllOrders() async {
    Database db = await instance.database;
    return await db.query('orders');
  }

  Future<int> updateOrder(Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row['id'];
    return await db.update('orders', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteOrder(int id) async {
    Database db = await instance.database;
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // --- Bookmark Methods ---
  Future<int> insertBookmark(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert('bookmarks', row);
  }

  Future<List<Map<String, dynamic>>> queryAllBookmarks() async {
    Database db = await instance.database;
    return await db.query('bookmarks');
  }

  Future<int> deleteBookmarkByName(String name) async {
    Database db = await instance.database;
    return await db.delete('bookmarks', where: 'name = ?', whereArgs: [name]);
  }

  Future<bool> isBookmarked(String name) async {
    Database db = await instance.database;
    var res = await db.query('bookmarks', where: 'name = ?', whereArgs: [name]);
    return res.isNotEmpty;
  }
}
