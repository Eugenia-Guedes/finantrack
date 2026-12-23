import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../../features/auth/presentation/screens/auth_loading_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/budgets/presentation/budgets_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

import '../../shared/widgets/main_scaffold.dart';
import 'router_refresh_notifier.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier();

  ref.listen(passwordRecoveryProvider, (previous, next) {
    if (next.hasValue && !next.isLoading) {
      ref.read(passwordRecoveryModeProvider.notifier).activate();
    }
  });

  ref.listen(authSessionStatusProvider, (previous, next) {
    refreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,

    redirect: (context, state) {
      final status = ref.read(authSessionStatusProvider);

      final location = state.uri.path;

      const publicRoutes = {'/login', '/register', '/forgot-password'};

      final isPublicRoute = publicRoutes.contains(location);

      final isLoadingRoute = location == '/loading';

      final isResetRoute = location == '/reset-password';

      switch (status) {
        case AuthSessionStatus.loading:
        case AuthSessionStatus.error:
          return isLoadingRoute ? null : '/loading';

        case AuthSessionStatus.unauthenticated:
          return isPublicRoute ? null : '/login';

        case AuthSessionStatus.passwordRecovery:
          return isResetRoute ? null : '/reset-password';

        case AuthSessionStatus.authenticated:
          if (isPublicRoute || isLoadingRoute || isResetRoute) {
            return '/';
          }

          return null;
      }
    },

    routes: [
      GoRoute(
        path: '/loading',
        name: 'loading',
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/transactions',
            name: 'transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/goals',
            name: 'goals',
            builder: (context, state) => const GoalsScreen(),
          ),
          GoRoute(
            path: '/budgets',
            name: 'budgets',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
