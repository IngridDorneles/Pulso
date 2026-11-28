import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Controller (MVC) da autenticação. As telas só observam o estado
/// e chamam métodos; as regras ficam no [AuthService].
class AuthController extends ChangeNotifier {
  AuthController(AuthService service)
      : _service = service,
        _user = service.currentUser();

  final AuthService _service;
  UserModel? _user;
  bool _loading = false;

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _loading;

  /// Retorna `null` em caso de sucesso ou a mensagem de erro.
  Future<String?> login(String email, String password) => _run(() async {
        _user = await _service.login(email: email, password: password);
      });

  /// Retorna `null` em caso de sucesso ou a mensagem de erro.
  Future<String?> register({
    required String name,
    required String ra,
    required String email,
    required String password,
  }) =>
      _run(() async {
        await _service.register(
          name: name,
          ra: ra,
          email: email,
          password: password,
        );
      });

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }

  Future<String?> _run(Future<void> Function() action) async {
    _loading = true;
    notifyListeners();
    try {
      // pequeno atraso só para o feedback visual do botão
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await action();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Algo deu errado. Tente novamente.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
