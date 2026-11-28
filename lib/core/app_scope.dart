import 'package:flutter/widgets.dart';

import '../controllers/auth_controller.dart';
import '../controllers/task_controller.dart';

/// Disponibiliza os controllers para toda a árvore de widgets
/// (injeção de dependência simples, sem pacotes externos).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.auth,
    required this.tasks,
    required super.child,
  });

  final AuthController auth;
  final TaskController tasks;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore de widgets.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      auth != oldWidget.auth || tasks != oldWidget.tasks;
}
