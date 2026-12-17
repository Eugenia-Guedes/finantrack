import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Sair da conta?'),
          content: const Text(
            'Você precisará entrar novamente para '
            'acessar suas informações financeiras.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final controller = ref.read(authControllerProvider.notifier);

    final recoveryMode = ref.read(passwordRecoveryModeProvider.notifier);

    final success = await controller.signOut();

    if (success) {
      recoveryMode.deactivate();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);
    final authState = ref.watch(authControllerProvider);

    final themeNotifier = ref.read(themeProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configurações',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gerencie sua conta e preferências.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Perfil do usuário
              if (user != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: colors.primaryContainer,
                          child: Text(
                            user.initials,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.displayName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(user.email, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Chip(
                          avatar: Icon(
                            user.isEmailVerified
                                ? Icons.verified_rounded
                                : Icons.info_outline,
                            size: 18,
                            color: user.isEmailVerified
                                ? colors.primary
                                : colors.error,
                          ),
                          label: Text(
                            user.isEmailVerified
                                ? 'E-mail verificado'
                                : 'E-mail não verificado',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Informações da conta
              Text(
                'Minha conta',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Nome'),
                      subtitle: Text(user?.displayName ?? ''),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('E-mail'),
                      subtitle: Text(user?.email ?? ''),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.currency_exchange),
                      title: Text('Moeda padrão'),
                      subtitle: Text('Real brasileiro (BRL)'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Preferências de aparência
              Text(
                'Aparência',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.light_mode_outlined),
                      title: const Text('Modo claro'),
                      trailing: themeMode == ThemeMode.light
                          ? Icon(Icons.check_circle, color: colors.primary)
                          : null,
                      onTap: () {
                        themeNotifier.toggleTheme(false);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Modo escuro'),
                      trailing: themeMode == ThemeMode.dark
                          ? Icon(Icons.check_circle, color: colors.primary)
                          : null,
                      onTap: () {
                        themeNotifier.toggleTheme(true);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings_brightness),
                      title: const Text('Tema do sistema'),
                      trailing: themeMode == ThemeMode.system
                          ? Icon(Icons.check_circle, color: colors.primary)
                          : null,
                      onTap: themeNotifier.setSystemTheme,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Informações do aplicativo
              Text(
                'Sobre o aplicativo',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Sobre o FinanTrack'),
                      subtitle: Text('Controle financeiro pessoal'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.verified_user_outlined),
                      title: Text('Segurança e privacidade'),
                      subtitle: Text(
                        'Dados protegidos por autenticação '
                        'e políticas de acesso.',
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.code_rounded),
                      title: Text('Versão'),
                      subtitle: Text('1.0.0 — Desenvolvimento'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Encerramento da sessão
              Text(
                'Sessão',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (authState.hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    authState.error.toString(),
                    style: TextStyle(color: colors.error),
                  ),
                ),

              Card(
                child: ListTile(
                  enabled: !authState.isLoading,
                  leading: Icon(Icons.logout_rounded, color: colors.error),
                  title: Text(
                    'Sair da conta',
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Encerrar a sessão neste dispositivo'),
                  trailing: authState.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: authState.isLoading
                      ? null
                      : () => _confirmSignOut(context, ref),
                ),
              ),

              const SizedBox(height: 32),
              Center(
                child: Text(
                  'FinanTrack • Controle financeiro pessoal',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
