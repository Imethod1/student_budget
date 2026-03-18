import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/animated_widgets.dart';

class FeasibilityCheckScreen extends ConsumerStatefulWidget {
  const FeasibilityCheckScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FeasibilityCheckScreen> createState() =>
      _FeasibilityCheckScreenState();
}

class _FeasibilityCheckScreenState
    extends ConsumerState<FeasibilityCheckScreen> {
  bool _isCreating = false;

  Future<Budget?> _ensureBudgetExists() async {
    final existingBudget = ref.read(currentBudgetProvider);
    if (existingBudget != null) return existingBudget;

    final inputs = ref.read(budgetSetupInputsProvider);
    if (inputs == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Budget setup data missing. Please restart setup.'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
      return null;
    }

    setState(() => _isCreating = true);
    try {
      await ref
          .read(currentBudgetNotifierProvider.notifier)
          .createBudget(inputs);
      return ref.read(currentBudgetProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save budget: ${e.toString()}'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  Future<void> _proceedToDashboard() async {
    final budget = await _ensureBudgetExists();
    if (budget == null) return;
    if (mounted) context.go('/dashboard');
  }

  Future<void> _openSolutionAction(int solutionNumber) async {
    final budget = await _ensureBudgetExists();
    if (budget == null || !mounted) return;

    switch (solutionNumber) {
      case 1:
        context.push('/budget-settings');
        break;
      case 2:
        context.push('/protection-floors');
        break;
      case 3:
        context.push('/future-income');
        break;
      case 4:
        context.push('/reports');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFeasible = ref.watch(enhancedFeasibilityCheckProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
    final weeklyRequired = ref.watch(calculatedWeeklyRequiredProvider);
    final difference = ref.watch(budgetDifferenceProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: isFeasible
                      ? _buildFeasibleState(context)
                      : _buildInfeasibleState(
                          context,
                          weeklyBudget,
                          weeklyRequired,
                          difference,
                        ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  onPressed: _proceedToDashboard,
                  isLoading: _isCreating,
                  child: Text(isFeasible
                      ? 'Go to My Dashboard'
                      : 'Continue with Adjustments'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeasibleState(BuildContext context) {
    final backendCarryover = ref.watch(lastBudgetCarryoverProvider);
    final previewCarryover = ref.watch(budgetCarryoverPreviewProvider);
    final carryover = backendCarryover ?? previewCarryover.valueOrNull;
    final isCheckingPreview =
        backendCarryover == null && previewCarryover.isLoading;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        const Icon(
          Icons.check_circle,
          size: 60,
          color: AppTheme.accent,
        ),
        const SizedBox(height: 16),
        Text(
          'Your Budget Is Ready',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Your budget covers your estimated living costs. You\'re all set to start tracking!',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
                height: 1.6,
              ),
          textAlign: TextAlign.center,
        ),
        if (isCheckingPreview) ...[
          const SizedBox(height: 20),
          Text(
            'Checking carry-over details from your previous budget...',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
        if (carryover != null &&
            (carryover['applied'] == true ||
                carryover['applied_to_total'] == true)) ...[
          const SizedBox(height: 20),
          _buildCarryoverBanner(context, carryover),
        ],
        const SizedBox(height: 60),
      ],
    );
  }

  String _fmtAmount(double v) =>
      'TZS ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  Widget _buildCarryoverBanner(
      BuildContext context, Map<String, dynamic> carryover) {
    final isPreview = carryover['is_preview'] == true;
    final savingsCarried =
        (carryover['savings_carried_forward'] as num?)?.toDouble() ?? 0;
    final emergencyCarried =
        (carryover['emergency_carried_forward'] as num?)?.toDouble() ?? 0;
    final adjustedSavings =
        (carryover['adjusted_savings_fund'] as num?)?.toDouble();
    final adjustedEmergency =
        (carryover['adjusted_emergency_fund'] as num?)?.toDouble();
    final adjustedTotal =
        (carryover['adjusted_total_money'] as num?)?.toDouble();
    final inputTotal = (carryover['input_total_money'] as num?)?.toDouble();
    final appliedToTotal = carryover['applied_to_total'] == true;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.07),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_outlined,
                  size: 15, color: AppTheme.accent),
              const SizedBox(width: 6),
              Text(
                isPreview
                    ? 'Carry-Over Preview Before Final Submit'
                    : 'Carry-Over Applied From Previous Budget',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accent,
                    ),
              ),
            ],
          ),
          if (isPreview) ...[
            const SizedBox(height: 4),
            Text(
              'These values are calculated from your active budget and emergency withdrawals.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          if (savingsCarried > 0)
            _buildCarryoverRow(
              context,
              'Savings balance carried',
              savingsCarried,
              appliedToTotal ? adjustedSavings : null,
            ),
          if (emergencyCarried > 0)
            _buildCarryoverRow(
              context,
              'Emergency balance carried',
              emergencyCarried,
              appliedToTotal ? adjustedEmergency : null,
            ),
          if (!appliedToTotal) ...[
            const SizedBox(height: 4),
            Text(
              'Your toggle keeps total budget unchanged; carry-over is shown for reference.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                  ),
            ),
          ],
          if (appliedToTotal &&
              adjustedTotal != null &&
              inputTotal != null) ...[
            const SizedBox(height: 6),
            const Divider(height: 1, thickness: 1),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Budget total (adjusted)',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: _fmtAmount(inputTotal),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                      ),
                      const TextSpan(text: '  '),
                      TextSpan(
                        text: _fmtAmount(adjustedTotal),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCarryoverRow(
    BuildContext context,
    String label,
    double added,
    double? newTotal,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppTheme.textMuted),
          ),
          Row(
            children: [
              Text(
                '+${_fmtAmount(added)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (newTotal != null) ...[
                Text(
                  '  →  ',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: AppTheme.textMuted),
                ),
                Text(
                  _fmtAmount(newTotal),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfeasibleState(
    BuildContext context,
    double weeklyBudget,
    double weeklyRequired,
    double difference,
  ) {
    return Column(
      children: [
        const Center(
          child: Icon(
            Icons.warning_amber_rounded,
            size: 60,
            color: AppTheme.warn,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Budget Needs Adjusting',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Your estimated weekly costs exceed your safe weekly limit. Let\'s fix this together.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
                height: 1.5,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),

        // Comparison grid
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface2,
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    Text(
                      'Your Weekly Limit',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weeklyBudget.toStringAsFixed(0),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppTheme.accent,
                            fontSize: 20,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TZS',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface2,
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    Text(
                      'Estimated Costs',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weeklyRequired.toStringAsFixed(0),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppTheme.danger,
                            fontSize: 20,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TZS',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        AlertBanner(
          message:
              'You\'re ${difference.abs().toStringAsFixed(0)} TZS over budget per week. Try one of these solutions:',
          type: AlertType.danger,
        ),

        const SizedBox(height: 16),

        Text(
          'Recommended Solutions',
          style: Theme.of(context).textTheme.titleSmall,
        ),

        const SizedBox(height: 8),

        // Solution 1
        _buildSolutionCard(
          context,
          '1',
          'Reduce Daily Costs',
          'Cut food/transport to your minimums to close the gap',
          isBold: true,
          onTap: () => _openSolutionAction(1),
        ),

        const SizedBox(height: 8),

        // Solution 2
        _buildSolutionCard(
          context,
          '2',
          'Lower Protection Funds',
          'Release some Emergency/Savings (above your floors)',
          onTap: () => _openSolutionAction(2),
        ),

        const SizedBox(height: 8),

        // Solution 3
        _buildSolutionCard(
          context,
          '3',
          'Extend Duration + Future Income',
          'Add expected income to bridge the gap',
          onTap: () => _openSolutionAction(3),
        ),

        const SizedBox(height: 8),

        // Solution 4
        _buildSolutionCard(
          context,
          '4',
          'Bare Essentials Mode',
          'Last resort — crisis budget projection',
          isWarning: true,
          onTap: () => _openSolutionAction(4),
        ),
      ],
    );
  }

  Widget _buildSolutionCard(
    BuildContext context,
    String number,
    String title,
    String description, {
    bool isBold = false,
    bool isWarning = false,
    required VoidCallback onTap,
  }) {
    final borderColor = isWarning
        ? AppTheme.danger
        : isBold
            ? AppTheme.accent
            : AppTheme.border;
    final bgColor = isWarning
        ? AppTheme.danger.withValues(alpha: 0.06)
        : isBold
            ? AppTheme.accent.withValues(alpha: 0.06)
            : AppTheme.surface2;
    final badgeBgColor = isWarning
        ? AppTheme.danger.withValues(alpha: 0.15)
        : isBold
            ? AppTheme.accent.withValues(alpha: 0.15)
            : AppTheme.surface2;
    final badgeTextColor = isWarning ? AppTheme.danger : AppTheme.accent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Center(
                  child: Text(
                    number,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '›',
                style: TextStyle(
                  fontSize: 18,
                  color: isBold ? AppTheme.accent : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
