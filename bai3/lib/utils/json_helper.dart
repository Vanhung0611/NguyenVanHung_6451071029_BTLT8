import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../data/models/task_model.dart';

class JsonHelper {
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/tasks_backup.json');
  }

  static Future<String> exportToJson(List<Task> tasks) async {
    final file = await _getFile();
    final jsonStr = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await file.writeAsString(jsonStr);
    return file.path;
  }

  static Future<List<Task>> importFromJson() async {
    final file = await _getFile();
    if (!await file.exists()) return [];
    final jsonStr = await file.readAsString();
    final List list = jsonDecode(jsonStr);
    return list.map((e) => Task.fromJson(e)).toList();
  }
}