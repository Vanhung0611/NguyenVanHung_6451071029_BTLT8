import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/expense_controller.dart';
import '../views/home_view.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Chi Tiêu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialBinding: BindingsBuilder(() {
        Get.put(ExpenseController());
      }),
      home: const HomeView(),
    );
  }
}