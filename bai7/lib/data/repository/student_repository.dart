import '../models/student_model.dart';
import '../../utils/database_helper.dart';

class StudentRepository {
  Future<int> insert(StudentModel s) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('students', s.toMap());
  }

  Future<List<StudentModel>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('students', orderBy: 'id DESC');
    return maps.map((m) => StudentModel.fromMap(m)).toList();
  }
}