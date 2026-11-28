import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/core/utils/task_sorter.dart';
import 'package:pulso/models/task_model.dart';

TaskModel _task(String title, {bool done = false, int minute = 0}) {
  final day = DateTime(2026, 11, 28);
  return TaskModel(
    id: '$title-$minute',
    title: title,
    date: day,
    createdAt: day.add(Duration(minutes: minute)),
    isDone: done,
  );
}

void main() {
  group('TaskSorter', () {
    test('pendentes primeiro, depois concluídas, ambas em ordem alfabética', () {
      final sorted = TaskSorter.sort([
        _task('Lavar louça', done: true),
        _task('estudar Flutter'),
        _task('Academia', done: true),
        _task('Comprar pão'),
        _task('Beber água'),
      ]);

      expect(sorted.map((t) => t.title).toList(), [
        'Beber água',
        'Comprar pão',
        'estudar Flutter',
        'Academia',
        'Lavar louça',
      ]);
    });

    test('ignora acentos e diferença entre maiúsculas e minúsculas', () {
      final sorted = TaskSorter.sort([
        _task('Óculos'),
        _task('abacate'),
        _task('Música'),
        _task('Árvore'),
      ]);

      expect(
        sorted.map((t) => t.title).toList(),
        ['abacate', 'Árvore', 'Música', 'Óculos'],
      );
    });

    test('títulos iguais mantêm a ordem de criação', () {
      final sorted = TaskSorter.sort([
        _task('Ler', minute: 5),
        _task('Ler', minute: 1),
      ]);

      expect(sorted.map((t) => t.id).toList(), ['Ler-1', 'Ler-5']);
    });
  });
}
