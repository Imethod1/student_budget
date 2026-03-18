import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _includeCarryoverInTotal = false;
  bool _carryoverPrefilledFromRoute = false;
  bool _didApplyRouteCarryoverOverride = false;
  bool _isStep1 = true;

  @override
  void initState() {
    super.initState();
    // Initialize with current value if any
    final currentInputs = ref.read(budgetSetupInputsProvider);
    _moneyController = TextEditingController(
      text: currentInputs != null
          ? currentInputs.totalMoney.toStringAsFixed(0)
          : '',
    );
    _selectedWeeks = currentInputs?.durationWeeks ?? 10;
    _includeCarryoverInTotal = currentInputs?.includeCarryoverInTotal ?? false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didApplyRouteCarryoverOverride) return;
    _didApplyRouteCarryoverOverride = true;

    final carryoverParam =
        GoRouterState.of(context).uri.queryParameters['carryover'];
    final override = _parseCarryoverOverride(carryoverParam);
    if (override == null) return;

    _carryoverPrefilledFromRoute = true;
    if (override != _includeCarryoverInTotal) {
      setState(() => _includeCarryoverInTotal = override);
    }
  }

  @override
  void dispose() {
    _moneyController.dispose();
    super.dispose();
  }

  double _parseMoney() {
    final normalized = _moneyController.text.replaceAll(',', '').trim();
    return double.tryParse(normalized) ?? 0;
  }

  Future<void> _showCustomDurationPicker() async {
    final controller = TextEditingController(text: _selectedWeeks.toString());

    final selectedWeeks = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Custom Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter number of weeks (1 - 52).'),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: 'e.g. 14',
                suffixText: 'weeks',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed == null || parsed < 1 || parsed > 52) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Please enter a valid duration (1 - 52 weeks).'),
                    backgroundColor: AppTheme.danger,
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, parsed);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (selectedWeeks == null) return;
    setState(() => _selectedWeeks = selectedWeeks);
  }

  void _handleNext() {
    if (!_isStep1) {
      // Moving from step 2 to step 3
      // Save inputs
      final money = _parseMoney();
      if (money <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter a valid total amount before continuing.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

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
        includeCarryoverInTotal: _includeCarryoverInTotal,
      );
      context.go('/budget-setup/step3');
    } else {
      // Moving from step 1 to step 2
      final money = _parseMoney();
      if (money <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter your total available money.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      setState(() => _isStep1 = false);
    }
  }

  bool? _parseCarryoverOverride(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    switch (normalized) {
      case '1':
      case 'true':
      case 'include':
        return true;
      case '0':
      case 'false':
      case 'exclude':
        return false;
      default:
        return null;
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
                        child: const Text('Back'),
                      ),
                    ),
                  if (!_isStep1) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleNext,
                      child: Text(
                        _isStep1
                            ? 'Next: Budget Duration'
                            : 'Next: Living Costs',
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
          'How much money\nmust you manage?',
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
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _ThousandsSeparatorInputFormatter(),
                  ],
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '600,000',
                    hintStyle: TextStyle(
                      fontSize: 28,
                      color: AppTheme.textMuted,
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
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Switch.adaptive(
                value: _includeCarryoverInTotal,
                onChanged: (value) {
                  setState(() => _includeCarryoverInTotal = value);
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Include previous protected balances',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'When enabled, previous savings and emergency carry-over are added to this budget and kept in protected balances.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_carryoverPrefilledFromRoute) ...[
          const SizedBox(height: 8),
          Text(
            'Prefilled from your period-end choice. You can change this anytime.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.accent,
                  fontSize: 11,
                ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep2() {
    final semesterWeeks = ref.watch(semesterWeeksProvider);
    final isCustomSelected =
        !{4, 6, 10, semesterWeeks}.contains(_selectedWeeks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2 of 4',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'How long must this\nmoney last?',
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
              label: '1 semester ($semesterWeeks w)',
              isSelected: _selectedWeeks == semesterWeeks,
              onPressed: () => setState(() => _selectedWeeks = semesterWeeks),
            ),
            PillButton(
              label: 'Custom',
              isSelected: isCustomSelected,
              onPressed: _showCustomDurationPicker,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Tip: Change default semester length in Profile > Budget > Semester Length.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your budget week runs in 7-day blocks from the day this period starts. If you begin on Wednesday, Week 1 ends on Tuesday.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
                fontSize: 11,
              ),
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
                '${_moneyController.text.isEmpty ? '-' : _moneyController.text} TZS',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.accent,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'entered in previous step',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (_includeCarryoverInTotal) ...[
                const SizedBox(height: 6),
                Text(
                  'Carry-over will be included at creation and remain protected in savings/emergency.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.accent,
                        fontSize: 11,
                      ),
                ),
              ],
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
    final totalMoney = _parseMoney();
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

class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(',', '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final formatted = _formatDigits(digits);
    final selectionFromRight =
        newValue.text.length - newValue.selection.extentOffset;
    final offset = (formatted.length - selectionFromRight)
        .clamp(0, formatted.length)
        .toInt();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  String _formatDigits(String digits) {
    final buffer = StringBuffer();

    for (int index = 0; index < digits.length; index++) {
      buffer.write(digits[index]);
      final remaining = digits.length - index - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }

    return buffer.toString();
  }
}
