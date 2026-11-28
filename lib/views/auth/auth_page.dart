import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../widgets/blob_background.dart';
import '../../widgets/brutal_box.dart';
import '../../widgets/ink_field.dart';
import '../../widgets/punch_button.dart';

/// Tela única de Login + Cadastro, alternadas por um seletor deslizante.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _submitted = false;

  final _name = TextEditingController();
  final _ra = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _ra.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _switchMode(bool isLogin) {
    if (isLogin == _isLogin) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLogin = isLogin;
      _submitted = false;
      _formKey = GlobalKey<FormState>(); // limpa mensagens de erro antigas
    });
  }

  void _showMessage(ScaffoldMessengerState messenger, String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_isLogin) {
      final error = await scope.auth.login(_email.text, _password.text);
      if (error != null) {
        _showMessage(messenger, error);
        return;
      }
      final user = scope.auth.user;
      if (user != null) scope.tasks.loadFor(user.email);
      return;
    }

    final error = await scope.auth.register(
      name: _name.text,
      ra: _ra.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (error != null) {
      _showMessage(messenger, error);
      return;
    }

    // Cadastro ok: volta para o login com o e-mail já preenchido.
    setState(() {
      _isLogin = true;
      _submitted = false;
      _formKey = GlobalKey<FormState>();
      _password.clear();
      _confirm.clear();
    });
    _showMessage(messenger, 'Conta criada! Agora é só entrar. ✨');
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).auth;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: Stack(
          children: [
            const Positioned.fill(child: BlobBackground()),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Logo(),
                        const SizedBox(height: 28),
                        _ModeToggle(isLogin: _isLogin, onChanged: _switchMode),
                        const SizedBox(height: 22),
                        ListenableBuilder(
                          listenable: auth,
                          builder: (context, _) => _buildFormCard(auth.isLoading),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(bool loading) {
    const gap = SizedBox(height: 16);

    return BrutalBox(
      shadowColor: _isLogin ? AppColors.magenta : AppColors.cyan,
      offset: const Offset(8, 8),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isLogin ? 'Que bom te ver!' : 'Crie sua conta',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isLogin
                    ? 'Entre para ver as tarefas do seu dia.'
                    : 'Leva menos de um minuto.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 20),
              if (!_isLogin) ...[
                InkField(
                  controller: _name,
                  label: 'Nome completo',
                  hint: 'Ex.: Mateus Silva',
                  icon: Icons.person_rounded,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                gap,
                InkField(
                  controller: _ra,
                  label: 'Meu RA',
                  hint: 'Somente números',
                  icon: Icons.badge_rounded,
                  validator: Validators.ra,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                ),
                gap,
              ],
              InkField(
                controller: _email,
                label: 'E-mail',
                hint: 'voce@email.com',
                icon: Icons.alternate_email_rounded,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              gap,
              InkField(
                controller: _password,
                label: 'Senha',
                hint: 'Mínimo de 6 caracteres',
                icon: Icons.lock_rounded,
                obscure: true,
                validator: Validators.password,
                textInputAction:
                    _isLogin ? TextInputAction.done : TextInputAction.next,
                onSubmitted: _isLogin ? (_) => _submit() : null,
              ),
              if (!_isLogin) ...[
                gap,
                InkField(
                  controller: _confirm,
                  label: 'Confirmar senha',
                  hint: 'Repita a senha',
                  icon: Icons.lock_reset_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirme sua senha';
                    }
                    if (value != _password.text) {
                      return 'As senhas não conferem';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 26),
              PunchButton(
                label: _isLogin ? 'Entrar' : 'Cadastrar',
                icon: _isLogin
                    ? Icons.arrow_forward_rounded
                    : Icons.person_add_alt_1_rounded,
                color: _isLogin ? AppColors.lime : AppColors.cyan,
                loading: loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => _switchMode(!_isLogin),
                  child: Text.rich(
                    TextSpan(
                      text: _isLogin ? 'Não é cadastrado? ' : 'Já tem conta? ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                      children: [
                        TextSpan(
                          text: _isLogin ? 'Cadastre-se' : 'Entrar',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.magenta,
                            decoration: TextDecoration.underline,
                            decorationThickness: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Transform.rotate(
              angle: -0.14,
              child: const BrutalBox(
                color: AppColors.lime,
                radius: 16,
                offset: Offset(4, 4),
                padding: EdgeInsets.all(10),
                child: Icon(Icons.bolt_rounded, size: 34, color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 16),
            const Text.rich(
              TextSpan(
                text: 'pulso',
                style: TextStyle(
                  fontSize: 52,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                  color: AppColors.ink,
                ),
                children: [
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: AppColors.magenta),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'seu dia, no ritmo certo.',
            style: TextStyle(
              color: AppColors.cream,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.isLogin, required this.onChanged});

  final bool isLogin;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: isLogin ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(
              children: [
                _segment('Entrar', isLogin, () => onChanged(true)),
                _segment('Cadastrar', !isLogin, () => onChanged(false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segment(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: active ? AppColors.lime : AppColors.ink,
              fontWeight: FontWeight.w900,
              fontSize: 15,
              letterSpacing: 0.6,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
