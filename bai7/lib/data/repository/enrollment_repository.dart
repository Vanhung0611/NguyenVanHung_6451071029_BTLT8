import '../models/enrollment_model.dart';
import '../models/course_model.dart';
import '../../utils/database_helper.dart';

class EnrollmentRepository {
  Future<int> enroll(EnrollmentModel e) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('enrollments', e.toMap());
  }

  Future<void> unenroll(int studentId, int courseId) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('enrollments',
        where: 'studentId = ? AND courseId = ?',
        whereArgs: [studentId, courseId]);
  }

  Future<List<int>> getEnrolledCourseIds(int studentId) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('enrollments',
        where: 'studentId = ?', whereArgs: [studentId]);
    return maps.map((m) => m['courseId'] as int).toList();
  }

  Future<List<CourseModel>> getCoursesOfStudent(int studentId) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.rawQuery('''
      SELECT courses.* FROM courses
      INNER JOIN enrollments ON courses.id = enrollments.courseId
      WHERE enrollments.studentId = ?
    ''', [studentId]);
    return maps.map((m) => CourseModel.fromMap(m)).toList();
  }
}