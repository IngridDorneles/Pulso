/// Validações dos formulários de login, cadastro e tarefas.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final RegExp _raRegex = RegExp(r'^\d{4,12}$');

  static String? name(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Informe seu nome';
    }
    return null;
  }

  static String? ra(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe seu RA';
    if (!_raRegex.hasMatch(text)) return 'O RA deve ter de 4 a 12 números';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe seu e-mail';
    if (!_emailRegex.hasMatch(text)) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Informe sua senha';
    if (value.length < 6) return 'A senha precisa de pelo menos 6 caracteres';
    return null;
  }

  static String? taskTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Dê um nome para a tarefa';
    if (text.length > 60) return 'Use no máximo 60 caracteres';
    return null;
  }
}
