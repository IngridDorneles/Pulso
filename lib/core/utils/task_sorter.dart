import '../../models/task_model.dart';
import 'text_utils.dart';

/// Regra de ordenação do app:
/// 1) tarefas pendentes primeiro, depois as concluídas;
/// 2) dentro de cada grupo, ordem alfabética (sem diferenciar
///    maiúsculas/minúsculas nem acentos).
class TaskSorter {
  TaskSorter._();

  static List<TaskModel> sort(Iterable<TaskModel> tasks) {
    final list = tasks.toList();
    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final byTitle =
          TextUtils.normalize(a.title).compareTo(TextUtils.normalize(b.title));
      if (byTitle != 0) return byTitle;
      return a.createdAt.compareTo(b.createdAt); // desempate estável
    });
    return list;
  }
}
