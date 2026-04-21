import '../models/category_model.dart';
import '../services/database_services.dart';

class CategoryRepository {
  final DatabaseService _dbService = DatabaseService();

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await _dbService.database;
    final maps = await db.query('categories', orderBy: 'name ASC');
    return maps.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await _dbService.database;
    return await db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await _dbService.database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await _dbService.database;
    // ON DELETE CASCADE removes related notes automatically
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}