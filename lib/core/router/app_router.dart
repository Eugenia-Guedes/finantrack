import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/budgets/presentation/budgets_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'dashboard',
          builder: (context, state) {
            return const DashboardScreen();
          },
        ),
        GoRoute(
          path: '/transactions',
          name: 'transactions',
          builder: (context, state) {
            return const TransactionsScreen();
          },
        ),
        GoRoute(
          path: '/reports',
          name: 'reports',
          builder: (context, state) {
            return const ReportsScreen();
          },
        ),
        GoRoute(
          path: '/goals',
          name: 'goals',
          builder: (context, state) {
            return const GoalsScreen();
          },
        ),
        GoRoute(
          path: '/budgets',
          name: 'budgets',
          builder: (context, state) {
            return const BudgetsScreen();
          },
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) {
            return const SettingsScreen();
          },
        ),
      ],
    ),
  ],
);
