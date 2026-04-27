import 'package:flutter/material.dart';
import '../controller/student_controller.dart';
import '../app/routes.dart';

class StudentListView extends StatefulWidget {
  const StudentListView({super.key});
  @override
  State<StudentListView> createState() => _StudentListViewState();
}

class _StudentListViewState extends State<StudentListView> {
  final _ctrl = StudentController();
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.load();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thêm sinh viên'),
        content: TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(hintText: 'Tên sinh viên'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (_nameCtrl.text.trim().isNotEmpty) {
                await _ctrl.add(_nameCtrl.text.trim());
                _nameCtrl.clear();
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sinh viên-6451071029'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.courses),
            tooltip: 'Môn học',
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.person_add),
      ),
      body: FutureBuilder(
        future: _ctrl.load(),
        builder: (_, __) => ListView.builder(
          itemCount: _ctrl.students.length,
          itemBuilder: (_, i) {
            final sv = _ctrl.students[i];
            return ListTile(
              leading: const Icon(Icons.person),
              title: Text(sv.name),
              subtitle: Text('ID: ${sv.id}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.enrollment,
                arguments: sv,
              ).then((_) => setState(() {})),
            );
          },
        ),
      ),
    );
  }
}