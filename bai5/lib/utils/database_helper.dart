import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../data/models/word_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dictionary.db');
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
      CREATE TABLE dictionary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word TEXT NOT NULL,
        meaning TEXT NOT NULL
      )
    ''');
  }

  Future<bool> isTableEmpty() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM dictionary'),
    );
    return count == 0;
  }

  Future<void> insertWordsFromJson() async {
    final isEmpty = await isTableEmpty();
    if (!isEmpty) return; // Chỉ insert lần đầu

    final String jsonString =
    await rootBundle.loadString('assets/data/dictionary.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    final db = await database;
    final batch = db.batch();
    for (var item in jsonList) {
      final word = WordModel.fromJson(item);
      batch.insert('dictionary', word.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<WordModel>> searchWords(String query) async {
    final db = await database;
    final results = await db.query(
      'dictionary',
      where: 'word LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'word ASC',
      limit: 50,
    );
    return results.map((map) => WordModel.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}