import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/task_controller.dart';
import '../data/widgets/task_title.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<TaskController>();
    final textCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List\n6451071029'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // Export button
          ElevatedButton.icon(
            onPressed: () async {
              final path = await ctrl.exportJson();
              Get.snackbar(
                'Export thành công',
                'Lưu tại: $path',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 3),
              );
            },
            icon: const Icon(Icons.upload_file, size: 18),
            label: const Text('Export'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.indigo,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
          const SizedBox(width: 8),
          // Import button
          ElevatedButton.icon(
            onPressed: () async {
              await ctrl.importJson();
              Get.snackbar(
                'Import thành công',
                'Đã tải dữ liệu từ JSON',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Import'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.indigo,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Input field
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textCtrl,
                    decoration: InputDecoration(
                      hintText: 'Nhập tên công việc...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (v) {
                      ctrl.addTask(v);
                      textCtrl.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ctrl.addTask(textCtrl.text);
                    textCtrl.clear();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),

          // Task list
          Expanded(
            child: Obx(() {
              if (ctrl.tasks.isEmpty) {
                return const Center(
                  child: Text(
                    'Chưa có task nào.\nThêm task mới ở trên!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.separated(
                itemCount: ctrl.tasks.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final task = ctrl.tasks[i];
                  return TaskTile(
                    task: task,
                    onToggle: () => ctrl.toggleTask(task),
                    onDelete: () => ctrl.deleteTask(task),
                  );
                },
              );
            }),
          ),

          // Stats bar
          Obx(() {
            final done = ctrl.tasks.where((t) => t.isDone).length;
            final total = ctrl.tasks.length;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Colors.indigo.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tổng: $total task',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text('Hoàn thành: $done/$total',
                      style: TextStyle(color: Colors.indigo.shade700)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}