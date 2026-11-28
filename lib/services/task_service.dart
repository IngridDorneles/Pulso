import '../models/task_model.dart';
import 'local_storage_service.dart';

/// Salva e carrega as tarefas de cada usuário separadamente.
class TaskService {
  TaskService(this._storage);

  final LocalStorageService _storage;

  String _key(String ownerEmail) => 'pulso.tasks.$ownerEmail';

  List<TaskModel> load(String ownerEmail) {
    final raw = _storage.readJsonList(_key(ownerEmail));
    if (raw == null) return <TaskModel>[];
    final tasks = <TaskModel>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        try {
          tasks.add(TaskModel.fromMap(item));
        } catch (_) {
          // ignora registros inválidos
        }
      }
    }
    return tasks;
  }

  Future<void> save(String ownerEmail, List<TaskModel> tasks) =>
      _storage.writeJson(
        _key(ownerEmail),
        tasks.map((task) => task.toMap()).toList(),
      );
}
