import 'package:flutter/material.dart';
import '../data/models/course_model.dart';
import '../data/repository/course_repository.dart';

class CourseController extends ChangeNotifier {
  final _repo = CourseRepository();
  List<CourseModel> courses = [];

  Future<void> load() async {
    courses = await _repo.getAll();
    notifyListeners();
  }

  Future<void> add(String name) async {
    await _repo.insert(CourseModel(name: name));
    await load();
  }
}