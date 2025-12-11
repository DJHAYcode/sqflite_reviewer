import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static const String dbName = 'item.db';
  static const int dbVersion = 1;

  static const String itemTb = 'item';
  static const String itemId = 'id';
  static const String itemName = 'name';

  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) {
      print("📂 Database already opened.");
      return _db!;
    }

    _db = await _initDb();
    print("✅ Database opened successfully.");
    return _db!;
  }

  static Future<Database> _initDb() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, dbName);

    print("📁 Initializing DB at: $path");

    return await openDatabase(
      path,
      version: dbVersion,
      onCreate: (db, version) async {
        print("🆕 Creating table '$itemTb'...");

        await db.execute('''
          CREATE TABLE $itemTb (
            $itemId INTEGER PRIMARY KEY AUTOINCREMENT,
            $itemName TEXT
          )
        ''');

        print("Table '$itemTb' created!");
      },
    );
  }

  // INSERT
  static Future<int> insertItem(Map<String, dynamic> data) async {
    final db = await database;
    int result = await db.insert(itemTb, data);
    print("Inserted item with ID: $result");
    return result;
  }

  // READ
  static Future<List<Map<String, dynamic>>> getItems() async {
    final db = await database;
    print("Fetching all items...");
    return await db.query(itemTb);
  }

  // UPDATE
  static Future<int> updateItem(Map<String, dynamic> data, int id) async {
    final db = await database;
    int result = await db.update(
      itemTb,
      data,
      where: '$itemId = ?',
      whereArgs: [id],
    );
    print("Updated item with ID: $id");
    return result;
  }

  // DELETE
  static Future<int> deleteItem(int id) async {
    final db = await database;
    int result = await db.delete(
      itemTb,
      where: '$itemId = ?',
      whereArgs: [id],
    );
    print("Deleted item with ID: $id");
    return result;
  }
}
