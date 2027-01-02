import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sqlite_api.dart';

class DBHelper {
  DBHelper._();

  static Database? _database;

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<Database> database() async {
    if (!isSupported) {
      throw UnsupportedError(
        'SQLite storage is only available on Android and iOS',
      );
    }
    final cached = _database;
    if (cached != null && cached.isOpen) return cached;

    final dbPath = await sql.getDatabasesPath();
    _database = await sql.openDatabase(
      path.join(dbPath, 'jokes.db'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE favoritedJokes(id INTEGER PRIMARY KEY, content TEXT)',
        );
        await db.execute(
          'CREATE TABLE userJokes(id INTEGER PRIMARY KEY, content TEXT)',
        );
      },
      version: 1,
    );
    return _database!;
  }

  static Future<void> insert(String table, Map<String, Object?> data) async {
    final db = await database();
    await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> remove(String table, Map<String, Object?> data) async {
    final db = await database();
    await db.delete(table, where: 'id = ?', whereArgs: [data['id']]);
  }

  static Future<List<Map<String, Object?>>> retrieveStoredJokes(
    String table,
  ) async {
    final db = await database();
    return db.query(table);
  }
}
