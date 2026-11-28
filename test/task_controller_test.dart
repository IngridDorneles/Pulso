import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/controllers/task_controller.dart';
import 'package:pulso/services/local_storage_service.dart';
import 'package:pulso/services/task_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const owner = 'mateus@email.com';
  final day = DateTime(2026, 11, 28);
  late TaskController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    controller = TaskController(TaskService(storage))..loadFor(owner);
  });

  test('nova tarefa começa como NÃO concluída', () async {
    await controller.add('Estudar', day);

    final tasks = controller.tasksFor(day);
    expect(tasks, hasLength(1));
    expect(tasks.first.isDone, isFalse);
  });

  test('marcar como concluída move a tarefa para depois das pendentes', () async {
    await controller.add('Arrumar quarto', day);
    await controller.add('Beber água', day);

    final first = controller.tasksFor(day).first;
    expect(first.title, 'Arrumar quarto');

    await controller.toggle(first.id);

    expect(
      controller.tasksFor(day).map((t) => t.title).toList(),
      ['Beber água', 'Arrumar quarto'],
    );
    expect(controller.doneFor(day).single.title, 'Arrumar quarto');
    expect(controller.pendingFor(day).single.title, 'Beber água');
  });

  test('desmarcar volta a tarefa para as pendentes', () async {
    await controller.add('Ler', day);
    final id = controller.tasksFor(day).single.id;

    await controller.toggle(id);
    await controller.toggle(id);

    expect(controller.pendingFor(day).single.title, 'Ler');
    expect(controller.doneFor(day), isEmpty);
  });

  test('remover e desfazer', () async {
    await controller.add('Treinar', day);
    final task = controller.tasksFor(day).single;

    await controller.remove(task.id);
    expect(controller.tasksFor(day), isEmpty);

    await controller.restore(task);
    expect(controller.tasksFor(day).single.title, 'Treinar');
  });

  test('tarefas ficam separadas por dia', () async {
    await controller.add('Hoje', day);
    await controller.add('Amanhã', day.add(const Duration(days: 1)));

    expect(controller.tasksFor(day).single.title, 'Hoje');
    expect(controller.summaries()['2026-11-29']?.pending, 1);
  });

  test('tarefas são salvas e recarregadas', () async {
    await controller.add('Persistir', day);

    final storage = await LocalStorageService.create();
    final reloaded = TaskController(TaskService(storage))..loadFor(owner);

    expect(reloaded.tasksFor(day).single.title, 'Persistir');
  });
}
