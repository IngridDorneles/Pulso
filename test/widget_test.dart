import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/app.dart';
import 'package:pulso/controllers/auth_controller.dart';
import 'package:pulso/controllers/task_controller.dart';
import 'package:pulso/services/auth_service.dart';
import 'package:pulso/services/local_storage_service.dart';
import 'package:pulso/services/task_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('abre na tela de login e alterna para cadastro', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final auth = AuthController(AuthService(storage));
    final tasks = TaskController(TaskService(storage));

    await tester.pumpWidget(PulsoApp(auth: auth, tasks: tasks));
    await tester.pump();

    expect(find.text('Que bom te ver!'), findsOneWidget);
    expect(find.text('NOME COMPLETO'), findsNothing);

    await tester.tap(find.text('Cadastrar'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Crie sua conta'), findsOneWidget);
    expect(find.text('NOME COMPLETO'), findsOneWidget);
    expect(find.text('MEU RA'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
  });
}
