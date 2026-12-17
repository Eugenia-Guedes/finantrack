import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/utils/auth_validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _registrationCompleted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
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
        .signUp(
          fullName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext();

      final repository = ref.read(authRepositoryProvider);

      if (repository.isAuthenticated) {
        context.go('/');
        return;
      }

      _passwordController.clear();
      _confirmPasswordController.clear();

      setState(() {
        _registrationCompleted = true;
      });
    }
  }

  Future<void> _resendConfirmation() async {
    final success = await ref
        .read(authControllerProvider.notifier)
        .resendConfirmationEmail(email: _emailController.text);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitação de confirmação enviada.')),
      );
    }
  }

  void _goToLogin() {
    ref.read(authControllerProvider.notifier).clearError();
    context.go('/login');
  }

  Widget _buildError(BuildContext context, Object error) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error.toString(),
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmation(BuildContext context, AsyncValue<void> authState) {
    final colors = Theme.of(context).colorScheme;

    return AuthLayout(
      title: 'Verifique seu e-mail',
      subtitle: 'Confirme seu cadastro para continuar.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.mark_email_read_outlined, size: 72, color: colors.primary),
          const SizedBox(height: 24),
          const Text(
            'Se o cadastro estiver disponível, '
            'você receberá um link de confirmação em:',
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
          if (authState.hasError) ...[
            const SizedBox(height: 16),
            _buildError(context, authState.error!),
          ],
          const SizedBox(height: 24),
          AuthButton(
            label: 'Reenviar confirmação',
            icon: Icons.send_outlined,
            onPressed: _resendConfirmation,
            isLoading: authState.isLoading,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: authState.isLoading ? null : _goToLogin,
            child: const Text('Voltar ao login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    if (_registrationCompleted) {
      return _buildConfirmation(context, authState);
    }

    return AuthLayout(
      title: 'Crie sua conta',
      subtitle: 'Comece a transformar sua vida financeira.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _nameController,
                label: 'Nome completo',
                icon: Icons.person_outline,
                validator: AuthValidators.fullName,
                autofillHints: const [AutofillHints.name],
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _emailController,
                label: 'E-mail',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: AuthValidators.email,
                autofillHints: const [AutofillHints.email],
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _passwordController,
                label: 'Senha',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: AuthValidators.password,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _confirmPasswordController,
                label: 'Confirmar senha',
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
              const _PasswordRequirements(),
              if (authState.hasError) ...[
                const SizedBox(height: 16),
                _buildError(context, authState.error!),
              ],
              const SizedBox(height: 24),
              AuthButton(
                label: 'Criar conta',
                icon: Icons.person_add_outlined,
                onPressed: _submit,
                isLoading: isLoading,
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Já possui uma conta?'),
                  TextButton(
                    onPressed: isLoading ? null : _goToLogin,
                    child: const Text('Entrar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    const requirements = [
      'Pelo menos 8 caracteres',
      'Uma letra maiúscula',
      'Uma letra minúscula',
      'Um número',
      'Um caractere especial',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Requisitos da senha',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...requirements.map(
            (requirement) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(requirement, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
