import 'package:flutter/material.dart';

import '../data/models/category_model.dart';
import '../data/repository/category_repository.dart';

class CategoryController extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    _categories = await _repository.getAllCategories();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCategory(String name) async {
    await _repository.insertCategory(CategoryModel(name: name.trim()));
    await loadCategories();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _repository.updateCategory(category);
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _repository.deleteCategory(id);
    await loadCategories();
  }
}