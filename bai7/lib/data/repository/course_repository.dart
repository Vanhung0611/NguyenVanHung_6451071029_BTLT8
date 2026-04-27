import '../models/course_model.dart';
import '../../utils/database_helper.dart';

class CourseRepository {
  Future<int> insert(CourseModel c) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('courses', c.toMap());
  }

  Future<List<CourseModel>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('courses', orderBy: 'id DESC');
    return maps.map((m) => CourseModel.fromMap(m)).toList();
  }
}