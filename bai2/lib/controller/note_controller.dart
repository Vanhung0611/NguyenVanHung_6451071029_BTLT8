import 'package:flutter/material.dart';

import '../data/models/note_model.dart';
import '../data/repository/note_repository.dart';

class NoteController extends ChangeNotifier {
  final NoteRepository _repository = NoteRepository();

  List<NoteModel> _notes = [];
  bool _isLoading = false;

  // null = show all categories
  int? _selectedCategoryId;

  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> loadNotes({int? categoryId}) async {
    _isLoading = true;
    notifyListeners();
    _selectedCategoryId = categoryId;
    _notes = await _repository.getNotes(categoryId: categoryId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> filterByCategory(int? categoryId) async {
    await loadNotes(categoryId: categoryId);
  }

  Future<void> addNote(String title, String content, int categoryId) async {
    final note = NoteModel(
      title: title.trim(),
      content: content.trim(),
      categoryId: categoryId,
    );
    await _repository.insertNote(note);
    await loadNotes(categoryId: _selectedCategoryId);
  }

  Future<void> updateNote(NoteModel note) async {
    await _repository.updateNote(note);
    await loadNotes(categoryId: _selectedCategoryId);
  }

  Future<void> deleteNote(int id) async {
    await _repository.deleteNote(id);
    await loadNotes(categoryId: _selectedCategoryId);
  }
}