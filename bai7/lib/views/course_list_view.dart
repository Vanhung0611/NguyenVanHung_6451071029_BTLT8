import 'package:flutter/material.dart';
import '../controller/course_controller.dart';

class CourseListView extends StatefulWidget {
  const CourseListView({super.key});
  @override
  State<CourseListView> createState() => _CourseListViewState();
}

class _CourseListViewState extends State<CourseListView> {
  final _ctrl = CourseController();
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
        title: const Text('Thêm môn học'),
        content: TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(hintText: 'Tên môn học'),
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
      appBar: AppBar(title: const Text('Danh sách môn học\n6451071029')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: _ctrl.load(),
        builder: (_, __) => ListView.builder(
          itemCount: _ctrl.courses.length,
          itemBuilder: (_, i) => ListTile(
            leading: const Icon(Icons.book),
            title: Text(_ctrl.courses[i].name),
            subtitle: Text('ID: ${_ctrl.courses[i].id}'),
          ),
        ),
      ),
    );
  }
}