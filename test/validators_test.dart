import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/core/utils/validators.dart';

void main() {
  test('e-mail', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('mateus@'), isNotNull);
    expect(Validators.email('mateus@email.com'), isNull);
  });

  test('senha', () {
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('nome', () {
    expect(Validators.name(' '), isNotNull);
    expect(Validators.name('Mateus'), isNull);
  });

  test('título da tarefa', () {
    expect(Validators.taskTitle('   '), isNotNull);
    expect(Validators.taskTitle('Estudar'), isNull);
  });
}
