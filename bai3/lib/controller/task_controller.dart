import 'package:get/get.dart';
import '../data/models/task_model.dart';
import '../data/repository/task_repository.dart';
import '../utils/json_helper.dart';

class TaskController extends GetxController {
  final _repo = TaskRepository();
  final tasks = <Task>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks() async {
    tasks.value = await _repo.getAllTasks();
  }

  Future<void> addTask(String title) async {
    if (title.trim().isEmpty) return;
    final id = await _repo.insertTask(Task(title: title.trim()));
    tasks.add(Task(id: id, title: title.trim()));
  }

  Future<void> toggleTask(Task task) async {
    final updated = task.copyWith(isDone: !task.isDone);
    await _repo.updateTask(updated);
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) tasks[idx] = updated;
  }

  Future<void> deleteTask(Task task) async {
    await _repo.deleteTask(task.id!);
    tasks.removeWhere((t) => t.id == task.id);
  }

  Future<String> exportJson() async {
    return JsonHelper.exportToJson(tasks);
  }

  Future<void> importJson() async {
    final imported = await JsonHelper.importFromJson();
    if (imported.isEmpty) return;
    await _repo.clearAll();
    await _repo.insertAll(imported);
    await loadTasks();
  }
}