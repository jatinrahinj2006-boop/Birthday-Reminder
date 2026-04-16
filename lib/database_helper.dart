import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('birthdays.db');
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
    await db.execute('''
      CREATE TABLE birthdays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        phone TEXT,
        birthday TEXT,
        message TEXT
      )
    ''');
  }

  Future<int> insertBirthday(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('birthdays', data);
  }

  Future<List<Map<String, dynamic>>> getAllBirthdays() async {
    final db = await database;
    return await db.query('birthdays');
  }

  Future<void> updateBirthday(int id, Map<String, dynamic> data) async {
    final db = await database;
    await db.update(
      'birthdays',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteBirthday(int id) async {
    final db = await database;
    await db.delete(
      'birthdays',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}