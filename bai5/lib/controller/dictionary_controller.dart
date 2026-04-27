import 'package:flutter/material.dart';
import '../data/models/word_model.dart';
import '../data/repository/dictionary_repository.dart';

class DictionaryController extends ChangeNotifier {
  final DictionaryRepository _repository = DictionaryRepository();

  List<WordModel> _results = [];
  bool _isLoading = false;
  bool _isInitializing = true;
  String _errorMessage = '';

  List<WordModel> get results => _results;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String get errorMessage => _errorMessage;

  Future<void> init() async {
    try {
      _isInitializing = true;
      notifyListeners();

      await _repository.initData();

      _isInitializing = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Lỗi khởi tạo dữ liệu: $e';
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _results = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _results = await _repository.searchWords(query);
    } catch (e) {
      _errorMessage = 'Lỗi tìm kiếm: $e';
      _results = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _results = [];
    _errorMessage = '';
    notifyListeners();
  }
}