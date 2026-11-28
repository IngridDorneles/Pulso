import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Camada fina sobre o SharedPreferences.
/// Para usar Firebase no futuro, basta trocar a implementação
/// dos services sem mexer nas telas.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async =>
      LocalStorageService(await SharedPreferences.getInstance());

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // dado corrompido: ignora e recomeça
    }
    return null;
  }

  List<dynamic>? readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {
      // dado corrompido: ignora e recomeça
    }
    return null;
  }

  Future<void> writeJson(String key, Object value) =>
      setString(key, jsonEncode(value));
}
