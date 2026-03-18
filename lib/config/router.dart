import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../screens/splash_screen.dart';
import '../screens/register_login_screen.dart';
import '../screens/budget_setup_step12_screen.dart';
import '../screens/budget_setup_step3_screen.dart';
import '../screens/feasibility_check_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/add_expense_screen.dart';
import '../screens/edit_expense_screen.dart';
import '../screens/expense_history_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/protected_funds_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/budget_settings_screen.dart';
import '../screens/protection_floors_screen.dart';
import '../screens/future_income_screen.dart';
import '../widgets/main_shell.dart';
import '../screens/admin_budget_review_screen.dart';
import '../screens/admin_expense_log_screen.dart';
import '../screens/reset_password_screen.dart';

/// Routes that are accessible without authentication.
const _publicRoutes = ['/', '/register', '/login', '/reset-password'];

/// Custom page transition: fade + slide from bottom
CustomTransitionPage<T> _slideFromBottomTransition<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 0.3);
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      var slideTween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: curve),
      );
      var fadeTween = Tween(begin: 0.0, end: 1.0);

      return SlideTransition(
        position: animation.drive(slideTween),
        child: FadeTransition(
          opacity: animation.drive(fadeTween),
          child: child,
        ),
      );
    },
  );
}

/// Custom page transition: fade only
CustomTransitionPage<T> _fadeTransition<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
  );
}

final routerProvider = Provider((ref) {
  // Listen to auth state so the router rebuilds on login/logout.
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isAdmin = ref.watch(isAdminProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isPublic = _publicRoutes.contains(location) ||
          location.startsWith('/budget-setup');
      if (!isAuthenticated && !isPublic) return '/login';
      if (location.startsWith('/admin') && !isAdmin) return '/dashboard';
      return null;
    },
    routes: [
      // Splash & Onboarding
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Register
      GoRoute(
        path: '/register',
        name: 'register',
        pageBuilder: (context, state) => _fadeTransition(
          child: const RegisterLoginScreen(),
          state: state,
        ),
      ),

      // Login
      GoRoute(
        path: '/login',
        name: 'login',
        pageBuilder: (context, state) => _fadeTransition(
          child: const RegisterLoginScreen(
            initialMode: AuthMode.login,
          ),
          state: state,
        ),
      ),

      // Password Reset — linked from email (token passed as query param ?token=...)
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        pageBuilder: (context, state) => _fadeTransition(
          child: ResetPasswordScreen(
            initialToken: state.uri.queryParameters['token'],
          ),
          state: state,
        ),
      ),

      // Budget Setup Wizard
      GoRoute(
        path: '/budget-setup',
        name: 'budget-setup',
        redirect: (context, state) => '/budget-setup/step1-2',
        routes: [
          GoRoute(
            path: 'step1-2',
            name: 'budget-setup-step1-2',
            pageBuilder: (context, state) => _slideFromBottomTransition(
              child: const BudgetSetupStep12Screen(),
              state: state,
            ),
          ),
          GoRoute(
            path: 'step3',
            name: 'budget-setup-step3',
            pageBuilder: (context, state) => _slideFromBottomTransition(
              child: const BudgetSetupStep3Screen(),
              state: state,
            ),
          ),
          GoRoute(
            path: 'feasibility',
            name: 'feasibility-check',
            pageBuilder: (context, state) => _slideFromBottomTransition(
              child: const FeasibilityCheckScreen(),
              state: state,
            ),
          ),
        ],
      ),

      // Protected Funds — full-screen, accessible from Dashboard
      GoRoute(
        path: '/protected-funds',
        name: 'protected-funds',
        pageBuilder: (context, state) => _slideFromBottomTransition(
          child: const ProtectedFundsScreen(),
          state: state,
        ),
      ),

      // Budget Settings — full-screen, accessible from Profile
      GoRoute(
        path: '/budget-settings',
        name: 'budget-settings',
        pageBuilder: (context, state) => _slideFromBottomTransition(
          child: const BudgetSettingsScreen(),
          state: state,
        ),
      ),

      // Protection Floors — full-screen, accessible from Profile
      GoRoute(
        path: '/protection-floors',
        name: 'protection-floors',
        pageBuilder: (context, state) => _slideFromBottomTransition(
          child: const ProtectionFloorsScreen(),
          state: state,
        ),
      ),

      // Future Income — full-screen, accessible from Profile
      GoRoute(
        path: '/future-income',
        name: 'future-income',
        pageBuilder: (context, state) => _slideFromBottomTransition(
          child: const FutureIncomeScreen(),
          state: state,
        ),
      ),

      // Edit Expense — full-screen, opened from History actions
      GoRoute(
        path: '/edit-expense',
        name: 'edit-expense',
        pageBuilder: (context, state) {
          final expense = state.extra as Expense?;
          if (expense == null) {
            return _slideFromBottomTransition(
              child: const Scaffold(
                body: Center(
                  child: Text('Expense details missing. Open from History.'),
                ),
              ),
              state: state,
            );
          }

          return _slideFromBottomTransition(
            child: EditExpenseScreen(expense: expense),
            state: state,
          );
        },
      ),

      // Admin Panel — full-screen, accessible from Profile
      GoRoute(
        path: '/admin',
        name: 'admin',
        pageBuilder: (context, state) => _slideFromBottomTransition(
          child: const AdminScreen(),
          state: state,
        ),
        routes: [
          GoRoute(
            path: 'budget-review',
            name: 'admin-budget-review',
            pageBuilder: (context, state) => _slideFromBottomTransition(
              child: const AdminBudgetReviewScreen(),
              state: state,
            ),
          ),
          GoRoute(
            path: 'expense-log',
            name: 'admin-expense-log',
            pageBuilder: (context, state) => _slideFromBottomTransition(
              child: const AdminExpenseLogScreen(),
              state: state,
            ),
          ),
        ],
      ),

      // ─── Main App Shell (persistent bottom nav) ───────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          // Branch 0: Home / Dashboard
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ]),

          // Branch 1: Add Expense
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/add-expense',
              name: 'add-expense',
              builder: (context, state) => const AddExpenseScreen(),
            ),
          ]),

          // Branch 2: History
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/history',
              name: 'history',
              builder: (context, state) => const ExpenseHistoryScreen(),
            ),
          ]),

          // Branch 3: Reports
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/reports',
              name: 'reports',
              builder: (context, state) => const ReportsScreen(),
            ),
          ]),

          // Branch 4: Profile
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});
