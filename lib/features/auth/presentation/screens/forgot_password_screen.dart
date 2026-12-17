import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/utils/auth_validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authControllerProvider).isLoading) {
      return;
    }

    if (!_emailSent && !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(email: _emailController.text);

    if (!mounted) return;

    if (success) {
      setState(() {
        _emailSent = true;
      });
    }
  }

  void _goToLogin() {
    ref.read(authControllerProvider.notifier).clearError();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final colors = Theme.of(context).colorScheme;

    return AuthLayout(
      title: _emailSent ? 'Verifique seu e-mail' : 'Esqueceu sua senha?',
      subtitle: _emailSent
          ? 'Siga as instruções para redefinir sua senha.'
          : 'Vamos ajudar você a recuperar sua conta.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            _emailSent
                ? Icons.mark_email_read_outlined
                : Icons.lock_reset_rounded,
            size: 72,
            color: colors.primary,
          ),
          const SizedBox(height: 24),
          if (_emailSent) ...[
            const Text(
              'Se existir uma conta vinculada ao e-mail '
              'informado, você receberá um link para '
              'redefinir sua senha.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _emailController.text.trim(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Verifique também sua caixa de spam '
              'ou lixo eletrônico.',
              textAlign: TextAlign.center,
            ),
          ] else ...[
            const Text(
              'Informe o e-mail cadastrado na sua conta.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: AuthTextField(
                controller: _emailController,
                label: 'E-mail',
                hint: 'seuemail@exemplo.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                validator: AuthValidators.email,
                enabled: !isLoading,
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
          if (authState.hasError) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                authState.error.toString(),
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ],
          const SizedBox(height: 24),
          AuthButton(
            label: _emailSent
                ? 'Reenviar e-mail'
                : 'Enviar link de recuperação',
            icon: Icons.send_outlined,
            onPressed: _submit,
            isLoading: isLoading,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: isLoading ? null : _goToLogin,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar ao login'),
          ),
        ],
      ),
    );
  }
}
