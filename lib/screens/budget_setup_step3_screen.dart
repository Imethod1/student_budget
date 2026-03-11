import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';

class BudgetSetupStep3Screen extends ConsumerStatefulWidget {
  const BudgetSetupStep3Screen({Key? key}) : super(key: key);

  @override
  ConsumerState<BudgetSetupStep3Screen> createState() =>
      _BudgetSetupStep3ScreenState();
}

class _BudgetSetupStep3ScreenState
    extends ConsumerState<BudgetSetupStep3Screen> {
  late TextEditingController _breakfastController;
  late TextEditingController _lunchController;
  late TextEditingController _dinnerController;
  late TextEditingController _transportCostController;
  late TextEditingController _academicEstimateController;
  late TextEditingController _breakfastMinController;
  late TextEditingController _lunchMinController;
  late TextEditingController _dinnerMinController;

  bool _showMinimums = false;
  int _campusDaysPerWeek = 4;

  @override
  void initState() {
    super.initState();
    _breakfastController = TextEditingController(text: '2000');
    _lunchController = TextEditingController(text: '4500');
    _dinnerController = TextEditingController(text: '3500');
    _transportCostController = TextEditingController(text: '800');
    _academicEstimateController = TextEditingController(text: '7000');
    _breakfastMinController = TextEditingController(text: '1500');
    _lunchMinController = TextEditingController(text: '3000');
    _dinnerMinController = TextEditingController(text: '2500');
  }

  @override
  void dispose() {
    _breakfastController.dispose();
    _lunchController.dispose();
    _dinnerController.dispose();
    _transportCostController.dispose();
    _academicEstimateController.dispose();
    _breakfastMinController.dispose();
    _lunchMinController.dispose();
    _dinnerMinController.dispose();
    super.dispose();
  }

  void _saveAndProceed() {
    try {
      final currentInputs = ref.read(budgetSetupInputsProvider);
      if (currentInputs != null) {
        ref.read(budgetSetupInputsProvider.notifier).state =
            currentInputs.copyWith(
          breakfastCost: double.parse(_breakfastController.text),
          lunchCost: double.parse(_lunchController.text),
          dinnerCost: double.parse(_dinnerController.text),
          transportCostPerTrip: double.parse(_transportCostController.text),
          campusDaysPerWeek: _campusDaysPerWeek,
          academicWeeklyEstimate:
              double.parse(_academicEstimateController.text),
          breakfastMin: _showMinimums
              ? double.tryParse(_breakfastMinController.text)
              : null,
          lunchMin:
              _showMinimums ? double.tryParse(_lunchMinController.text) : null,
          dinnerMin:
              _showMinimums ? double.tryParse(_dinnerMinController.text) : null,
        );
      }
      context.go('/budget-setup/feasibility');
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid numbers'),
          backgroundColor: AppTheme.danger,
        ),
      );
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
              const WizardProgressIndicator(currentStep: 2, totalSteps: 4),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Step 3 of 4',
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 8),
                      Text(
                        'Estimate your weekly\nliving costs ðŸ½ï¸',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 20),

                      // â”€â”€ Daily Meals â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      const _SectionLabel(label: 'Daily Meals'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MealBox(
                              icon: 'ðŸŒ…',
                              name: 'Breakfast',
                              controller: _breakfastController,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MealBox(
                              icon: 'â˜€ï¸',
                              name: 'Lunch',
                              controller: _lunchController,
                              isActive: true,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MealBox(
                              icon: 'ðŸŒ™',
                              name: 'Dinner',
                              controller: _dinnerController,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // â”€â”€ Transport â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      const _SectionLabel(label: 'Transport'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Cost per trip',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppTheme.textMuted),
                                ),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 70,
                                      child: TextField(
                                        controller: _transportCostController,
                                        keyboardType: TextInputType.number,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary,
                                        ),
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const Text(
                                      ' TZS',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Campus days / week',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppTheme.textMuted),
                                ),
                                Row(
                                  children: [3, 4, 5].map((days) {
                                    final sel = _campusDaysPerWeek == days;
                                    return GestureDetector(
                                      onTap: () => setState(
                                          () => _campusDaysPerWeek = days),
                                      child: Container(
                                        margin: const EdgeInsets.only(left: 6),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: sel
                                              ? AppTheme.accent
                                                  .withValues(alpha: 0.15)
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: sel
                                                ? AppTheme.accent
                                                : AppTheme.border,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                              AppRadius.sm),
                                        ),
                                        child: Text(
                                          '$days',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: sel
                                                ? AppTheme.accent
                                                : AppTheme.textMuted,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // â”€â”€ Academic Weekly â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      const _SectionLabel(label: 'Academic Weekly'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stationery, printing, etc.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.textMuted),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: _academicEstimateController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.accent,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // â”€â”€ Minimums hint â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showMinimums = !_showMinimums),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.accent2.withValues(alpha: 0.08),
                            border: Border.all(
                                color: AppTheme.accent2.withValues(alpha: 0.2)),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'ðŸ’¡ Set your MINIMUMS too',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.accent2,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    _showMinimums
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    color: AppTheme.accent2,
                                    size: 16,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'What\'s the absolute least you can spend on food, '
                                'transport & academic? Used if your budget needs adjusting.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                  height: 1.5,
                                ),
                              ),
                              if (!_showMinimums) ...[
                                const SizedBox(height: 6),
                                const Text(
                                  '+ Set minimums →',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.accent2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      if (_showMinimums) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                                child: _MinimumField(
                                    label: 'ðŸŒ… Breakfast min',
                                    controller: _breakfastMinController)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _MinimumField(
                                    label: 'â˜€ï¸ Lunch min',
                                    controller: _lunchMinController)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _MinimumField(
                                    label: 'ðŸŒ™ Dinner min',
                                    controller: _dinnerMinController)),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAndProceed,
                  child: const Text('Check Feasibility â†’'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.textMuted,
          letterSpacing: 0.5,
        ),
      );
}

class _MealBox extends StatelessWidget {
  final String icon;
  final String name;
  final TextEditingController controller;
  final bool isActive;
  final ValueChanged<String> onChanged;

  const _MealBox({
    required this.icon,
    required this.name,
    required this.controller,
    this.isActive = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isActive ? AppTheme.accent : AppTheme.border,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            onChanged: onChanged,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isActive ? AppTheme.accent2 : AppTheme.textPrimary,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimumField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _MinimumField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: '0',
              hintStyle: TextStyle(color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
