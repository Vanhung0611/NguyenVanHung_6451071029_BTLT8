import '../models/note_model.dart';
import '../services/database_services.dart';

class NoteRepository {
  final DatabaseService _dbService = DatabaseService();

  /// Returns all notes joined with categories (to get categoryName).
  /// Pass [categoryId] to filter by category, or null for all.
  Future<List<NoteModel>> getNotes({int? categoryId}) async {
    final db = await _dbService.database;

    const sql = '''
      SELECT n.id, n.title, n.content, n.categoryId,
             c.name AS categoryName
      FROM   notes n
      INNER JOIN categories c ON c.id = n.categoryId
      WHERE  (? IS NULL OR n.categoryId = ?)
      ORDER  BY n.id DESC
    ''';

    final maps = await db.rawQuery(sql, [categoryId, categoryId]);
    return maps.map((m) => NoteModel.fromMap(m)).toList();
  }

  Future<int> insertNote(NoteModel note) async {
    final db = await _dbService.database;
    return await db.insert('notes', note.toMap());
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
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}