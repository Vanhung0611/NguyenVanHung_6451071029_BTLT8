import 'package:flutter/material.dart';
import '../data/models/student_model.dart';
import '../data/models/course_model.dart';
import '../data/models/enrollment_model.dart';
import '../data/repository/course_repository.dart';
import '../data/repository/enrollment_repository.dart';

class EnrollmentView extends StatefulWidget {
  const EnrollmentView({super.key});
  @override
  State<EnrollmentView> createState() => _EnrollmentViewState();
}

class _EnrollmentViewState extends State<EnrollmentView> {
  final _courseRepo = CourseRepository();
  final _enrollRepo = EnrollmentRepository();

  List<CourseModel> _allCourses = [];
  List<int> _enrolledIds = [];
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final student = ModalRoute.of(context)!.settings.arguments as StudentModel;
    final courses = await _courseRepo.getAll();
    final enrolledIds = await _enrollRepo.getEnrolledCourseIds(student.id!);
    setState(() {
      _allCourses = courses;
      _enrolledIds = enrolledIds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final student = ModalRoute.of(context)!.settings.arguments as StudentModel;

    return Scaffold(
      appBar: AppBar(title: Text('Đăng ký môn - ${student.name}')),
      body: _allCourses.isEmpty
          ? const Center(child: Text('Chưa có môn học nào'))
          : ListView.builder(
        itemCount: _allCourses.length,
        itemBuilder: (_, i) {
          final course = _allCourses[i];
          final isEnrolled = _enrolledIds.contains(course.id);
          return CheckboxListTile(
            title: Text(course.name),
            subtitle: Text(isEnrolled ? '✅ Đã đăng ký' : 'Chưa đăng ký'),
            value: isEnrolled,
            onChanged: (val) async {
              if (val == true) {
                await _enrollRepo.enroll(EnrollmentModel(
                  studentId: student.id!,
                  courseId: course.id!,
                ));
              } else {
                await _enrollRepo.unenroll(student.id!, course.id!);
              }
              await _loadData();
            },
          );
        },
      ),
    );
  }
}