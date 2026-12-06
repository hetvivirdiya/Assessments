import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'food_item.dart';

class MydbHelper {
  static const String _databaseName = 'food_bookmarks.db';
  static const int _databaseVersion = 1;

  // Bookmark table
  static const String table1 = 'bookmarks';

  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnPrice = 'price';
  static const String columnDescription = 'description';

  static Database? _database;

  // Singleton constructor
  MydbHelper._privateConstructor();

  static final MydbHelper instance =
      MydbHelper._privateConstructor();

  // Database getter
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();

    return _database!;
  }

  // Initialize database
  Future<Database> _initDatabase() async {
    Directory documentsDirectory =
        await getApplicationDocumentsDirectory();

    String path = join(
      documentsDirectory.path,
      _databaseName,
    );

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // Create bookmarks table
  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE $table1 (
        $columnId INTEGER PRIMARY KEY,
        $columnName TEXT NOT NULL,
        $columnPrice REAL NOT NULL,
        $columnDescription TEXT NOT NULL
      )
    ''');
  }

  // Insert bookmark
  Future<int> insertdata(
    Map<String, dynamic> row,
  ) async {
    Database db = await instance.database;

    return await db.insert(
      table1,
      row,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Add food item to bookmarks
  Future<void> addBookmark(
    FoodItem food,
  ) async {
    Database db = await instance.database;

    await db.insert(
      table1,
      {
        columnId: food.id,
        columnName: food.name,
        columnPrice: food.price,
        columnDescription: food.description,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // View all bookmarks
  Future<List<Map<String, dynamic>>> queryAllRows() async {
    Database db = await instance.database;

    return await db.query(
      table1,
      orderBy: '$columnName ASC',
    );
  }

  // Get all bookmarks as FoodItem objects
  Future<List<FoodItem>> getBookmarks() async {
    Database db = await instance.database;

    List<Map<String, dynamic>> result =
        await db.query(table1);

    return result.map((row) {
      return FoodItem(
        id: row[columnId] as int,
        name: row[columnName] as String,
        price: (row[columnPrice] as num).toDouble(),
        description: row[columnDescription] as String,
      );
    }).toList();
  }

  // Check whether food is bookmarked
  Future<bool> isBookmarked(int id) async {
    Database db = await instance.database;

    List<Map<String, dynamic>> result =
        await db.query(
      table1,
      columns: [columnId],
      where: '$columnId = ?',
      whereArgs: [id],
    );

    return result.isNotEmpty;
  }

  // Delete bookmark
  Future<int> deletedata(int id) async {
    Database db = await instance.database;

    return await db.delete(
      table1,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // Remove bookmark using the Section C method name
  Future<void> removeBookmark(int id) async {
    await deletedata(id);
  }

  // Close database
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
