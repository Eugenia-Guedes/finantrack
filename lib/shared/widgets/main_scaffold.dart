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
    '/categories',
    '/reports',
    '/goals',
    '/budgets',
    '/settings',
  ];

  static const _labels = [
    'Início',
    'Transações',
    'Categorias',
    'Relatórios',
    'Metas',
    'Orçamentos',
    'Configurações',
  ];

  static const _icons = [
    Icons.dashboard_outlined,
    Icons.swap_horiz_rounded,
    Icons.category_outlined,
    Icons.pie_chart_outline,
    Icons.flag_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.settings_outlined,
  ];

  static const _mobileRoutes = ['/', '/transactions', '/reports', '/goals'];

  static const _moreRoutes = ['/categories', '/budgets', '/settings'];

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    final index = _routes.indexOf(location);

    return index == -1 ? 0 : index;
  }

  int _getMobileSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    final index = _mobileRoutes.indexOf(location);

    if (index != -1) {
      return index;
    }

    if (_moreRoutes.contains(location)) {
      return _mobileRoutes.length;
    }

    return 0;
  }

  void _navigate(BuildContext context, int index) {
    context.go(_routes[index]);
  }

  Future<void> _showMoreMenu(BuildContext context) async {
    final currentLocation = GoRouterState.of(context).uri.path;

    final selectedRoute = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);

        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Mais opções',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  for (final route in _moreRoutes)
                    ListTile(
                      key: ValueKey('more-menu-$route'),
                      leading: Icon(_icons[_routes.indexOf(route)]),
                      title: Text(_labels[_routes.indexOf(route)]),
                      selected: currentLocation == route,
                      trailing: currentLocation == route
                          ? const Icon(Icons.check)
                          : const Icon(Icons.chevron_right),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () {
                        Navigator.of(sheetContext).pop(route);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!context.mounted || selectedRoute == null) {
      return;
    }

    context.go(selectedRoute);
  }

  void _navigateMobile(BuildContext context, int index) {
    if (index == _mobileRoutes.length) {
      _showMoreMenu(context);
      return;
    }

    context.go(_mobileRoutes[index]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _getSelectedIndex(context);

    final mobileSelectedIndex = _getMobileSelectedIndex(context);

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
                  scrollable: true,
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
                  selectedIndex: mobileSelectedIndex,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  onDestinationSelected: (index) {
                    _navigateMobile(context, index);
                  },
                  destinations: [
                    for (final route in _mobileRoutes)
                      NavigationDestination(
                        icon: Icon(_icons[_routes.indexOf(route)]),
                        label: _labels[_routes.indexOf(route)],
                      ),
                    const NavigationDestination(
                      icon: Icon(Icons.more_horiz),
                      label: 'Mais',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
