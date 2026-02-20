import 'package:hive_flutter/hive_flutter.dart';
import 'package:sync_guard/src/models/sync_task.dart';

class SyncStorage {
  static const String _boxName = 'sync_guard_queue';
  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  Future<void> saveTask(SyncTask task) async {
    await _box.put(task.id, task.toMap());
  }

  Future<void> removeTask(String id) async {
    await _box.delete(id);
  }

  List<SyncTask> getTasks() {
    final tasks = _box.values.map((e) => SyncTask.fromMap(e)).toList();
    tasks.sort((a, b) => a.createdAt.compareTo(b.createdAt)); // Oldest first
    return tasks;
  }

  bool get isEmpty => _box.isEmpty;
}
