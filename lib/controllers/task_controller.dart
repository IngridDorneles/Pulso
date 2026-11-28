import 'package:flutter/foundation.dart';

import '../core/utils/date_helper.dart';
import '../core/utils/task_sorter.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

/// Resumo de um dia, usado nas bolinhas do calendário.
class DaySummary {
  const DaySummary({this.pending = 0, this.done = 0});

  final int pending;
  final int done;

  int get total => pending + done;
}

/// Controller (MVC) das tarefas: adicionar, remover, marcar e ordenar.
class TaskController extends ChangeNotifier {
  TaskController(this._service);

  final TaskService _service;
  String? _owner;
  List<TaskModel> _tasks = <TaskModel>[];
  int _idSeed = 0;

  void loadFor(String ownerEmail) {
    _owner = ownerEmail;
    _tasks = _service.load(ownerEmail);
    notifyListeners();
  }

  void clear() {
    _owner = null;
    _tasks = <TaskModel>[];
    notifyListeners();
  }

  /// Tarefas do dia já ordenadas: pendentes (A–Z) e depois concluídas (A–Z).
  List<TaskModel> tasksFor(DateTime day) =>
      TaskSorter.sort(_tasks.where((t) => DateHelper.isSameDay(t.date, day)));

  List<TaskModel> pendingFor(DateTime day) =>
      tasksFor(day).where((t) => !t.isDone).toList();

  List<TaskModel> doneFor(DateTime day) =>
      tasksFor(day).where((t) => t.isDone).toList();

  int get totalPending => _tasks.where((t) => !t.isDone).length;
  int get totalDone => _tasks.where((t) => t.isDone).length;

  /// Mapa "aaaa-mm-dd" -> resumo do dia.
  Map<String, DaySummary> summaries() {
    final result = <String, DaySummary>{};
    for (final task in _tasks) {
      final key = DateHelper.key(task.date);
      final current = result[key] ?? const DaySummary();
      result[key] = DaySummary(
        pending: current.pending + (task.isDone ? 0 : 1),
        done: current.done + (task.isDone ? 1 : 0),
      );
    }
    return result;
  }

  Future<void> add(String title, DateTime day) async {
    final now = DateTime.now();
    final task = TaskModel(
      id: '${now.microsecondsSinceEpoch}-${_idSeed++}',
      title: title.trim(),
      date: DateHelper.dateOnly(day),
      createdAt: now,
      isDone: false,
    );
    _tasks = [..._tasks, task];
    await _persist();
  }

  Future<void> toggle(String id) async {
    _tasks = _tasks
        .map((t) => t.id == id ? t.copyWith(isDone: !t.isDone) : t)
        .toList();
    await _persist();
  }

  Future<void> remove(String id) async {
    _tasks = _tasks.where((t) => t.id != id).toList();
    await _persist();
  }

  /// Usado pelo botão "Desfazer" depois de remover.
  Future<void> restore(TaskModel task) async {
    if (_tasks.any((t) => t.id == task.id)) return;
    _tasks = [..._tasks, task];
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners(); // atualiza a tela na hora
    final owner = _owner;
    if (owner != null) await _service.save(owner, _tasks);
  }
}
