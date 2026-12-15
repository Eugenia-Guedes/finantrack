import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/theme_provider.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  static const _routes = [
    '/',
    '/transactions',
    '/reports',
    '/goals',
    '/budgets',
    '/settings',
  ];

  static const _labels = [
    'Início',
    'Transações',
    'Relatórios',
    'Metas',
    'Orçamentos',
    'Configurações',
  ];

  static const _icons = [
    Icons.dashboard_outlined,
    Icons.swap_horiz_rounded,
    Icons.pie_chart_outline,
    Icons.flag_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.settings_outlined,
  ];

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    final index = _routes.indexOf(location);

    return index == -1 ? 0 : index;
  }

  void _navigate(BuildContext context, int index) {
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _getSelectedIndex(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;
        final isExtended = constraints.maxWidth >= 1100;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isDesktop ? _labels[selectedIndex] : 'FinanTrack',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Alterar tema',
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                onPressed: () {
                  ref.read(themeProvider.notifier).toggleTheme(!isDark);
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (isDesktop) ...[
                NavigationRail(
                  extended: isExtended,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) {
                    _navigate(context, index);
                  },
                  labelType: isExtended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          size: 36,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        if (isExtended) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'FinanTrack',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  destinations: List.generate(
                    _routes.length,
                    (index) => NavigationRailDestination(
                      icon: Icon(_icons[index]),
                      label: Text(_labels[index]),
                    ),
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
              ],
              Expanded(child: child),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  onDestinationSelected: (index) {
                    _navigate(context, index);
                  },
                  destinations: List.generate(
                    _routes.length,
                    (index) => NavigationDestination(
                      icon: Icon(_icons[index]),
                      label: _labels[index],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
