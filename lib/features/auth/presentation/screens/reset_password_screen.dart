import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/utils/auth_validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_text_field.dart';
import '../providers/auth_session_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordUpdated = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authControllerProvider).isLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(newPassword: _passwordController.text);

    if (!mounted) return;

    if (success) {
      _passwordController.clear();
      _confirmPasswordController.clear();

      setState(() {
        _passwordUpdated = true;
      });
    }
  }

  Future<void> _finish() async {
    final recoveryMode = ref.read(passwordRecoveryModeProvider.notifier);

    final success = await ref.read(authControllerProvider.notifier).signOut();

    if (success) {
      recoveryMode.deactivate();
    }

    if (!mounted) return;

    if (success) {
      context.go('/login');
    }
  }

  Widget _buildError(BuildContext context, Object error) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        error.toString(),
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final colors = Theme.of(context).colorScheme;

    if (_passwordUpdated) {
      return AuthLayout(
        title: 'Senha redefinida!',
        subtitle: 'Sua senha foi atualizada com sucesso.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 80,
              color: colors.primary,
            ),
            const SizedBox(height: 24),
            const Text(
              'Agora você pode acessar sua conta '
              'utilizando a nova senha.',
              textAlign: TextAlign.center,
            ),
            if (authState.hasError) ...[
              const SizedBox(height: 16),
              _buildError(context, authState.error!),
            ],
            const SizedBox(height: 24),
            AuthButton(
              label: 'Ir para o login',
              icon: Icons.login_rounded,
              onPressed: _finish,
              isLoading: isLoading,
            ),
          ],
        ),
      );
    }

    return AuthLayout(
      title: 'Crie uma nova senha',
      subtitle: 'Escolha uma senha segura para sua conta.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.enhanced_encryption_outlined,
                size: 64,
                color: colors.primary,
              ),
              const SizedBox(height: 24),
              AuthTextField(
                controller: _passwordController,
                label: 'Nova senha',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: AuthValidators.password,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _confirmPasswordController,
                label: 'Confirmar nova senha',
                icon: Icons.lock_reset_outlined,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (value) => AuthValidators.confirmPassword(
                  value,
                  _passwordController.text,
                ),
                enabled: !isLoading,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Requisitos da senha',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text('• Pelo menos 8 caracteres'),
                    Text('• Uma letra maiúscula'),
                    Text('• Uma letra minúscula'),
                    Text('• Um número'),
                    Text('• Um caractere especial'),
                  ],
                ),
              ),
              if (authState.hasError) ...[
                const SizedBox(height: 16),
                _buildError(context, authState.error!),
              ],
              const SizedBox(height: 24),
              AuthButton(
                label: 'Redefinir senha',
                icon: Icons.lock_reset_rounded,
                onPressed: _submit,
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
