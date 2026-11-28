import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/user_model.dart';
import 'local_storage_service.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Autenticação local: usuários e sessão ficam salvos no aparelho.
class AuthService {
  AuthService(this._storage);

  final LocalStorageService _storage;

  static const String _usersKey = 'pulso.users';
  static const String _sessionKey = 'pulso.session';

  Map<String, dynamic> _users() =>
      _storage.readJsonMap(_usersKey) ?? <String, dynamic>{};

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static String hashPassword(String email, String password) {
    final bytes = utf8.encode('pulso::${_normalizeEmail(email)}::$password');
    return sha256.convert(bytes).toString();
  }

  Future<UserModel> register({
    required String name,
    required String ra,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final users = _users();

    if (users.containsKey(normalizedEmail)) {
      throw const AuthException('Este e-mail já está cadastrado.');
    }

    final user = UserModel(
      name: name.trim(),
      ra: ra.trim(),
      email: normalizedEmail,
      passwordHash: hashPassword(normalizedEmail, password),
    );

    users[normalizedEmail] = user.toMap();
    await _storage.writeJson(_usersKey, users);
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final raw = _users()[normalizedEmail];

    if (raw is! Map<String, dynamic>) {
      throw const AuthException('E-mail não encontrado. Que tal se cadastrar?');
    }

    final user = UserModel.fromMap(raw);
    if (user.passwordHash != hashPassword(normalizedEmail, password)) {
      throw const AuthException('Senha incorreta. Tente de novo.');
    }

    await _storage.setString(_sessionKey, normalizedEmail);
    return user;
  }

  /// Usuário com sessão ativa (login mantido entre aberturas do app).
  UserModel? currentUser() {
    final email = _storage.getString(_sessionKey);
    if (email == null) return null;
    final raw = _users()[email];
    if (raw is Map<String, dynamic>) return UserModel.fromMap(raw);
    return null;
  }

  Future<void> logout() => _storage.remove(_sessionKey);
}
