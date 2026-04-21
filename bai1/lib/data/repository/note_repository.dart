import 'package:sqflite/sqflite.dart';

import '../models/note_model.dart';
import '../services/database_service.dart';

class NoteRepository {
  final DatabaseService _dbService = DatabaseService();

  Future<List<NoteModel>> getAllNotes() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps =
    await db.query('notes', orderBy: 'id DESC');
    return maps.map((map) => NoteModel.fromMap(map)).toList();
  }

  Future<int> insertNote(NoteModel note) async {
    final db = await _dbService.database;
    return await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateNote(NoteModel note) async {
    final db = await _dbService.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}