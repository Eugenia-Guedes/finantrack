import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Configurações',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.palette_outlined),
                title: Text('Aparência'),
                subtitle: Text('Personalize o tema do aplicativo'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.light_mode_outlined),
                title: const Text('Modo claro'),
                trailing: themeMode == ThemeMode.light
                    ? const Icon(Icons.check_circle)
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).toggleTheme(false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: const Text('Modo escuro'),
                trailing: themeMode == ThemeMode.dark
                    ? const Icon(Icons.check_circle)
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).toggleTheme(true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_brightness),
                title: const Text('Tema do sistema'),
                trailing: themeMode == ThemeMode.system
                    ? const Icon(Icons.check_circle)
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).setSystemTheme();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Sobre o FinanTrack'),
            subtitle: Text('Versão 1.0.0 - Em desenvolvimento'),
          ),
        ),
      ],
    );
  }
}
