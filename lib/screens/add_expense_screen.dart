import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/notification_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/animated_widgets.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  late TextEditingController _amountController;
  ExpenseCategory? _selectedCategory;
  late TextEditingController _noteController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submitExpense() async {
    if (_amountController.text.isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter amount and select category'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '').trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final budget = ref.read(currentBudgetProvider);
    if (budget == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('No active budget found. Please set up a budget first.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final spendableRemaining = ref.read(totalRemainingProvider);
    if (amount > spendableRemaining) {
      final proceed = await _confirmOverspend(
        amount: amount,
        spendableRemaining: spendableRemaining,
      );
      if (!proceed) return;
    }

    setState(() => _isSubmitting = true);

    try {
      await ref.read(expensesNotifierProvider.notifier).addExpense(
            budgetId: budget.id,
            amount: amount,
            category: _selectedCategory!,
            note: _noteController.text.isEmpty ? null : _noteController.text,
          );

      final categorySummaries = ref.read(categorySummariesProvider);
      final weeklySpent = ref.read(currentWeekExpensesProvider);
      final weeklyBudget = ref.read(calculatedWeeklyBudgetProvider);

      await NotificationService.instance.checkAndNotify(
        budget: budget,
        categorySummaries: categorySummaries,
        weeklySpent: weeklySpent,
        weeklyBudget: weeklyBudget,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense saved! 💾'),
            backgroundColor: AppTheme.accent,
            duration: Duration(milliseconds: 1500),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) context.go('/dashboard');
      }
    } on DioException catch (e) {
      final message =
          (e.response?.data as Map<String, dynamic>?)?['message'] as String? ??
              'Failed to save expense';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<bool> _confirmOverspend({
    required double amount,
    required double spendableRemaining,
  }) async {
    final overBy = (amount - spendableRemaining).clamp(0, double.infinity);

    final shouldProceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Spendable Limit Warning'),
        content: Text(
          spendableRemaining <= 0
              ? 'You have no spendable balance left. Logging this expense will increase overspending by ${amount.toStringAsFixed(0)} TZS.\n\nProtected funds (savings and emergency) are not automatically used.'
              : 'This expense exceeds your spendable remaining by ${overBy.toStringAsFixed(0)} TZS.\n\nProtected funds (savings and emergency) are not automatically used.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Log Anyway'),
          ),
        ],
      ),
    );

    return shouldProceed ?? false;
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inline header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add Expense',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      Text(
                        _getFormattedDate(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Instruction
                  Text(
                    'How much did you spend?',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Amount Display
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          onChanged: (_) => setState(() {}),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                color: _amountController.text.isEmpty
                                    ? AppTheme.textMuted
                                    : AppTheme.accent,
                              ),
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  color:
                                      AppTheme.textMuted.withValues(alpha: 0.3),
                                ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            prefixText: 'TZS ',
                            prefixStyle:
                                Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Category Selection
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: ExpenseCategory.values
                        .where((c) => c != ExpenseCategory.other)
                        .map((category) {
                      final isSelected = _selectedCategory == category;
                      return CategoryPill(
                        category: category,
                        isSelected: isSelected,
                        onPressed: () {
                          setState(() => _selectedCategory = category);
                          HapticFeedback.mediumImpact();
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Note Field (optional)
                  Text(
                    'Note (optional)',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  TextField(
                    controller: _noteController,
                    maxLines: 2,
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: 'e.g., Books for class, Lunch at D.K...',
                      hintStyle: const TextStyle(color: AppTheme.textMuted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: const BorderSide(color: AppTheme.border),
                      ),
                      contentPadding: const EdgeInsets.all(AppSpacing.md),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Quick tip
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppTheme.accent,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Tip: Enter amount and category first. Note is optional.',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.accent,
                                      fontSize: 12,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedButton(
                      onPressed: _submitExpense,
                      isLoading: _isSubmitting,
                      backgroundColor: AppTheme.accent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Save Expense',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.bgPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ));
  }
}
