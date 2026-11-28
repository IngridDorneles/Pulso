import 'package:flutter/material.dart';

import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart';
import 'core/app_scope.dart';
import 'core/theme/app_theme.dart';
import 'views/auth/auth_page.dart';
import 'views/home/home_page.dart';

class PulsoApp extends StatelessWidget {
  const PulsoApp({super.key, required this.auth, required this.tasks});

  final AuthController auth;
  final TaskController tasks;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      auth: auth,
      tasks: tasks,
      child: MaterialApp(
        title: 'Pulso',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}

/// Decide qual tela mostrar: login/cadastro ou calendário.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).auth;
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        final user = auth.user;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          child: user == null
              ? const AuthPage(key: ValueKey('auth'))
              : HomePage(key: ValueKey('home-${user.email}')),
        );
      },
    );
  }
}
