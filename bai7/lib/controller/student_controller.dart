import 'package:flutter/material.dart';
import '../data/models/student_model.dart';
import '../data/repository/student_repository.dart';

class StudentController extends ChangeNotifier {
  final _repo = StudentRepository();
  List<StudentModel> students = [];

  Future<void> load() async {
    students = await _repo.getAll();
    notifyListeners();
  }

  Future<void> add(String name) async {
    await _repo.insert(StudentModel(name: name));
    await load();
  }
}