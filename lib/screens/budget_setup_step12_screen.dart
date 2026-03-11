import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/budget_calculator.dart';
import '../widgets/common_widgets.dart';

class BudgetSetupStep12Screen extends ConsumerStatefulWidget {
  const BudgetSetupStep12Screen({Key? key}) : super(key: key);

  @override
  ConsumerState<BudgetSetupStep12Screen> createState() =>
      _BudgetSetupStep12ScreenState();
}

class _BudgetSetupStep12ScreenState
    extends ConsumerState<BudgetSetupStep12Screen> {
  late TextEditingController _moneyController;
  int _selectedWeeks = 10;
  bool _isStep1 = true;

  @override
  void initState() {
    super.initState();
    // Initialize with current value if any
    final currentInputs = ref.read(budgetSetupInputsProvider);
    _moneyController = TextEditingController(
      text: currentInputs?.totalMoney.toString() ?? '',
    );
    _selectedWeeks = currentInputs?.durationWeeks ?? 10;
  }

  @override
  void dispose() {
    _moneyController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (!_isStep1) {
      // Moving from step 2 to step 3
      // Save inputs
      final money = double.tryParse(_moneyController.text) ?? 0;
      ref.read(budgetSetupInputsProvider.notifier).state = BudgetSetupInputs(
        totalMoney: money,
        durationWeeks: _selectedWeeks,
        breakfastCost: 2000,
        lunchCost: 4500,
        dinnerCost: 3500,
        mealsPerDay: 3,
        transportCostPerTrip: 800,
        tripsPerDay: 2,
        campusDaysPerWeek: 4,
        academicWeeklyEstimate: 7000,
        savingsFloor: 15000,
        emergencyFloor: 30000,
      );
      context.go('/budget-setup/step3');
    } else {
      // Moving from step 1 to step 2
      setState(() => _isStep1 = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Progress indicator
              WizardProgressIndicator(
                currentStep: _isStep1 ? 0 : 1,
                totalSteps: 4,
              ),

              const SizedBox(height: 20),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: _isStep1 ? _buildStep1() : _buildStep2(),
                ),
              ),

              const SizedBox(height: 20),

              // Navigation buttons
              Row(
                children: [
                  if (!_isStep1)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _isStep1 = true);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.border),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('← Back'),
                      ),
                    ),
                  if (!_isStep1) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleNext,
                      child: Text(
                        _isStep1
                            ? 'Next: Budget Duration →'
                            : 'Next: Living Costs →',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 1 of 4',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'How much money\nmust you manage? 💰',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Text(
          'Enter your total available money (lump-sum allowance, sponsorship, etc.)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.accent, width: 2),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Text(
                'TZS ',
                style: TextStyle(
                  fontSize: 18,
                  color: AppTheme.textMuted,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _moneyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                    fontFamily: 'Fraunces',
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '600000',
                    hintStyle: TextStyle(
                      fontSize: 28,
                      color: AppTheme.textMuted,
                      fontFamily: 'Fraunces',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Include all money available for this period',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2 of 4',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'How long must this\nmoney last? 📅',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Text(
          'Budget Duration',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            PillButton(
              label: '4 weeks',
              isSelected: _selectedWeeks == 4,
              onPressed: () => setState(() => _selectedWeeks = 4),
            ),
            PillButton(
              label: '6 weeks',
              isSelected: _selectedWeeks == 6,
              onPressed: () => setState(() => _selectedWeeks = 6),
            ),
            PillButton(
              label: '10 weeks',
              isSelected: _selectedWeeks == 10,
              onPressed: () => setState(() => _selectedWeeks = 10),
            ),
            PillButton(
              label: '1 semester',
              isSelected: _selectedWeeks == 15,
              onPressed: () => setState(() => _selectedWeeks = 15),
            ),
            PillButton(
              label: 'Custom',
              isSelected: false,
              onPressed: () {
                // TODO: Show date range picker
              },
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Your Total Money recap card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface2,
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Total Money',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 6),
              Text(
                '${_moneyController.text} TZS',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.accent,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'entered in previous step',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Calculated preview card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.06),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: _buildCalculatedPreview(),
        ),
      ],
    );
  }

  Widget _buildCalculatedPreview() {
    final totalMoney = double.tryParse(_moneyController.text) ?? 0;
    final savings = BudgetCalculator.calculateSavingsTotal(
      totalMoney,
      BudgetCalculator.defaultSavingsRate,
    );
    final emergency = BudgetCalculator.calculateEmergencyTotal(
      totalMoney,
      BudgetCalculator.defaultEmergencyRate,
    );
    final spendable = BudgetCalculator.calculateSpendableMoney(
      totalMoney,
      savings,
      emergency,
    );
    final weeklyBudget = _selectedWeeks == 0
        ? 0
        : BudgetCalculator.calculateWeeklyBudget(spendable, _selectedWeeks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Calculated Preview',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        _buildPreviewRow(
          'Emergency (10%)',
          '${emergency.toStringAsFixed(0)} TZS',
          AppTheme.warn,
        ),
        const SizedBox(height: 5),
        _buildPreviewRow(
          'Savings (5%)',
          '${savings.toStringAsFixed(0)} TZS',
          AppTheme.accent,
        ),
        const SizedBox(height: 8),
        Container(
          height: 1,
          color: AppTheme.border,
          margin: const EdgeInsets.symmetric(vertical: 4),
        ),
        const SizedBox(height: 8),
        _buildPreviewRow(
          'Safe Weekly Limit',
          '${weeklyBudget.toStringAsFixed(0)} TZS',
          AppTheme.accent,
          isBold: true,
        ),
      ],
    );
  }

  Widget _buildPreviewRow(
    String label,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textMuted,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 12,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: valueColor,
            fontFamily: isBold ? 'Fraunces' : 'DM Sans',
          ),
        ),
      ],
    );
  }
}
