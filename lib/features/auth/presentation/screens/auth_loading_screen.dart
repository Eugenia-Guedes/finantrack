import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class AuthLoadingScreen extends ConsumerWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 46,
                    color: colors.onPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'FinanTrack',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Suas finanças, sob controle.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                if (authState.hasError) ...[
                  Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
                  const SizedBox(height: 16),
                  const Text(
                    'Não foi possível verificar sua sessão.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      ref.invalidate(authStateProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                ] else ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  const Text('Verificando sua sessão...'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
