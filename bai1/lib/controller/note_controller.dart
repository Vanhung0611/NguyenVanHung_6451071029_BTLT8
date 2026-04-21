import 'package:flutter/material.dart';

import '../data/models/note_model.dart';
import '../data/repository/note_repository.dart';

class NoteController extends ChangeNotifier {
  final NoteRepository _repository = NoteRepository();

  List<NoteModel> _notes = [];
  bool _isLoading = false;

  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;

  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    _notes = await _repository.getAllNotes();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addNote(String title, String content) async {
    final note = NoteModel(title: title.trim(), content: content.trim());
    await _repository.insertNote(note);
    await loadNotes();
  }

  Future<void> updateNote(NoteModel note) async {
    await _repository.updateNote(note);
    await loadNotes();
  }

  Future<void> deleteNote(int id) async {
    await _repository.deleteNote(id);
    await loadNotes();
  }
}