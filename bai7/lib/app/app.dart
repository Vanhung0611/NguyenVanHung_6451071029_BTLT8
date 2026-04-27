import 'package:flutter/material.dart';
import '../app/routes.dart';
import '../views/student_list_view.dart';
import '../views/course_list_view.dart';
import '../views/enrollment_view.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý Sinh viên',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const StudentListView(),
        AppRoutes.courses: (_) => const CourseListView(),
        AppRoutes.enrollment: (_) => const EnrollmentView(),
      },
    );
  }
}