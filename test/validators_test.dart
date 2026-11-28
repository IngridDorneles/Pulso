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

  test('RA', () {
    expect(Validators.ra(''), isNotNull);
    expect(Validators.ra('12a4'), isNotNull);
    expect(Validators.ra('5555555'), isNull);
  });

  test('título da tarefa', () {
    expect(Validators.taskTitle('   '), isNotNull);
    expect(Validators.taskTitle('Estudar'), isNull);
  });
}
