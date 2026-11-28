import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart';
import 'services/auth_service.dart';
import 'services/local_storage_service.dart';
import 'services/task_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await LocalStorageService.create();
  final auth = AuthController(AuthService(storage));
  final tasks = TaskController(TaskService(storage));

  // Se já existe sessão salva, carrega as tarefas do usuário.
  final user = auth.user;
  if (user != null) tasks.loadFor(user.email);

  runApp(PulsoApp(auth: auth, tasks: tasks));
}
