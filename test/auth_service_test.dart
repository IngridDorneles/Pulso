import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/services/auth_service.dart';
import 'package:pulso/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    service = AuthService(await LocalStorageService.create());
  });

  Future<void> registerMateus() => service.register(
        name: 'Mateus Silva',
        ra: '5555555',
        email: 'Mateus@Email.com',
        password: '123456',
      );

  test('cadastro seguido de login', () async {
    await registerMateus();
    expect(service.currentUser(), isNull); // cadastro não loga sozinho

    final user = await service.login(
      email: 'mateus@email.com',
      password: '123456',
    );

    expect(user.firstName, 'Mateus');
    expect(user.ra, '5555555');
    expect(service.currentUser()?.email, 'mateus@email.com');
  });

  test('não permite e-mail duplicado', () async {
    await registerMateus();
    await expectLater(registerMateus(), throwsA(isA<AuthException>()));
  });

  test('senha errada é recusada', () async {
    await registerMateus();
    await expectLater(
      service.login(email: 'mateus@email.com', password: 'errada'),
      throwsA(isA<AuthException>()),
    );
  });

  test('e-mail inexistente é recusado', () async {
    await expectLater(
      service.login(email: 'ninguem@email.com', password: '123456'),
      throwsA(isA<AuthException>()),
    );
  });

  test('senha não é salva em texto puro', () async {
    await registerMateus();
    final user = await service.login(
      email: 'mateus@email.com',
      password: '123456',
    );
    expect(user.passwordHash, isNot('123456'));
    expect(user.passwordHash, hasLength(64)); // SHA-256 em hexadecimal
  });

  test('logout encerra a sessão', () async {
    await registerMateus();
    await service.login(email: 'mateus@email.com', password: '123456');
    await service.logout();
    expect(service.currentUser(), isNull);
  });
}
