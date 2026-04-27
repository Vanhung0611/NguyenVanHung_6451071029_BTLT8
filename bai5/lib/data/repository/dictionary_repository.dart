import '../models/word_model.dart';
import '../../utils/database_helper.dart';

class DictionaryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> initData() async {
    await _dbHelper.insertWordsFromJson();
  }

  Future<List<WordModel>> searchWords(String query) async {
    if (query.trim().isEmpty) return [];
    return await _dbHelper.searchWords(query.trim());
  }
}