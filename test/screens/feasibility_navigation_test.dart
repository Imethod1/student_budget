import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:student_budget_manager/models/models.dart';
import 'package:student_budget_manager/providers/providers.dart';
import 'package:student_budget_manager/screens/feasibility_check_screen.dart';

void main() {
  group('Feasibility solution navigation', () {
    final cases = <_SolutionCase>[
      const _SolutionCase(
        title: 'Reduce Daily Costs',
        expectedTargetText: 'budget-settings-target',
      ),
      const _SolutionCase(
        title: 'Lower Protection Funds',
        expectedTargetText: 'protection-floors-target',
      ),
      const _SolutionCase(
        title: 'Extend Duration + Future Income',
        expectedTargetText: 'future-income-target',
      ),
      const _SolutionCase(
        title: 'Bare Essentials Mode',
        expectedTargetText: 'reports-target',
      ),
    ];

    for (final testCase in cases) {
      testWidgets('${testCase.title} opens correct route', (tester) async {
        final router = _buildRouter();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentBudgetProvider.overrideWith((ref) => _fakeBudget()),
              enhancedFeasibilityCheckProvider.overrideWith((ref) => false),
              calculatedWeeklyBudgetProvider.overrideWith((ref) => 50000),
              calculatedWeeklyRequiredProvider.overrideWith((ref) => 65000),
              budgetDifferenceProvider.overrideWith((ref) => -15000),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        await tester.pumpAndSettle();

        final cardLabel = find.text(testCase.title);
        expect(cardLabel, findsOneWidget);

        await tester.ensureVisible(cardLabel);
        await tester.tap(cardLabel);
        await tester.pumpAndSettle();

        expect(find.text(testCase.expectedTargetText), findsOneWidget);
      });
    }
  });
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/budget-setup/feasibility',
    routes: [
      GoRoute(
        path: '/budget-setup/feasibility',
        builder: (context, state) => const FeasibilityCheckScreen(),
      ),
      GoRoute(
        path: '/budget-settings',
        builder: (context, state) =>
            const _RouteTargetPage(label: 'budget-settings-target'),
      ),
      GoRoute(
        path: '/protection-floors',
        builder: (context, state) =>
            const _RouteTargetPage(label: 'protection-floors-target'),
      ),
      GoRoute(
        path: '/future-income',
        builder: (context, state) =>
            const _RouteTargetPage(label: 'future-income-target'),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) =>
            const _RouteTargetPage(label: 'reports-target'),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) =>
            const _RouteTargetPage(label: 'dashboard-target'),
      ),
    ],
  );
}

Budget _fakeBudget() {
  final startDate = DateTime(2026, 1, 1);
  return Budget(
    id: 'budget-1',
    userId: 'user-1',
    totalMoney: 1000000,
    durationWeeks: 10,
    savingsRate: 0.05,
    emergencyRate: 0.10,
    savingsFloor: 50000,
    emergencyFloor: 100000,
    futureIncomeAmount: null,
    futureIncomeWeek: null,
    futureIncomeCertainty: null,
    savingsTotal: 50000,
    emergencyTotal: 100000,
    spendableMoney: 850000,
    weeklyBudget: 85000,
    startDate: startDate,
    endDate: startDate.add(const Duration(days: 70)),
    createdAt: startDate,
    isFeasible: false,
    feasibilityStatus: 'infeasible',
    categoryAllocations: const {
      'food': 350000,
      'transport': 180000,
      'academic': 120000,
      'personal': 180000,
      'other': 170000,
    },
  );
}

class _RouteTargetPage extends StatelessWidget {
  final String label;

  const _RouteTargetPage({required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(label)),
    );
  }
}

class _SolutionCase {
  final String title;
  final String expectedTargetText;

  const _SolutionCase({
    required this.title,
    required this.expectedTargetText,
  });
}
