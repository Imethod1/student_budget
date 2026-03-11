import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/accessibility_widgets.dart';

class ExpenseHistoryScreen extends ConsumerStatefulWidget {
  const ExpenseHistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExpenseHistoryScreen> createState() =>
      _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends ConsumerState<ExpenseHistoryScreen> {
  ExpenseCategory? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final allExpenses = ref.watch(allExpensesProvider);
    final weeklyExpenses = ref.watch(currentWeekExpensesProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);

    // Filter expenses
    final filteredExpenses = _selectedFilter == null
        ? allExpenses
        : allExpenses.where((e) => e.category == _selectedFilter).toList();

    // Group by date
    final groupedByDate = <String, List<Expense>>{};
    for (final expense in filteredExpenses) {
      final dateStr = _formatDate(expense.date);
      groupedByDate.putIfAbsent(dateStr, () => []).add(expense);
    }

    // Sort dates (newest first)
    final sortedDates = groupedByDate.keys.toList()
      ..sort((a, b) => _parseDate(b).compareTo(_parseDate(a)));

    final weeklyTotal = weeklyExpenses;

    return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inline title
                  Text(
                    'History',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: 'Fraunces',
                          fontWeight: FontWeight.w700,
                        ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Weekly Summary
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'This Week',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            Text(
                              '${(weeklyTotal / weeklyBudget * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: _getStatusColor(
                                      weeklyTotal,
                                      weeklyBudget,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ProgressBar(
                          progress:
                              (weeklyTotal / weeklyBudget).clamp(0.0, 1.0),
                          color: _getStatusColor(weeklyTotal, weeklyBudget),
                          showPercentage: false,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AccessibleAmount(
                          amount: weeklyTotal,
                          label: 'Weekly total spent',
                          currency: 'TZS',
                          child: Text(
                            '${weeklyTotal.toStringAsFixed(0)} of ${weeklyBudget.toStringAsFixed(0)} TZS',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Category Filter
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // All filter
                        GestureDetector(
                          onTap: () {
                            setState(() => _selectedFilter = null);
                          },
                          child: PillButton(
                            label: 'All',
                            isSelected: _selectedFilter == null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Category filters
                        ...ExpenseCategory.values
                            .where((c) => c != ExpenseCategory.other)
                            .map((category) {
                          final isSelected = _selectedFilter == category;
                          return Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _selectedFilter = category);
                              },
                              child: PillButton(
                                label: category.label,
                                isSelected: isSelected,
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Expense List
                  if (filteredExpenses.isEmpty)
                    EmptyStatePlaceholder(
                      icon: Icons.receipt_long_outlined,
                      title: _selectedFilter == null
                          ? 'No expenses yet'
                          : 'No ${_selectedFilter!.label} expenses',
                      subtitle: _selectedFilter == null
                          ? 'Start tracking by adding your first expense'
                          : 'Try selecting a different category',
                      action: _selectedFilter == null
                          ? ElevatedButton.icon(
                              onPressed: () => context.go('/add-expense'),
                              icon: const Icon(Icons.add, size: 20),
                              label: const Text('Add Expense'),
                            )
                          : null,
                    )
                  else
                    Column(
                      children: sortedDates.map((dateStr) {
                        final expenses = groupedByDate[dateStr]!;
                        final dayTotal = expenses.fold<double>(
                          0,
                          (sum, expense) => sum + expense.amount,
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date header
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    dateStr,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppTheme.textMuted,
                                          fontSize: 12,
                                        ),
                                  ),
                                  AccessibleAmount(
                                    amount: dayTotal,
                                    label: 'Total expenses for $dateStr',
                                    currency: 'TZS',
                                    child: Text(
                                      '-${dayTotal.toStringAsFixed(0)} TZS',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppTheme.danger,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Expense items
                            ...expenses.map((expense) {
                              return GestureDetector(
                                onLongPress: () {
                                  _showExpenseOptions(context, expense);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.md,
                                    horizontal: AppSpacing.md,
                                  ),
                                  margin: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Category icon + name
                                      Row(
                                        children: [
                                          AccessibleIcon(
                                            icon: expense.category.emoji,
                                            label: expense.category.label,
                                            child: Text(
                                              expense.category.emoji,
                                              style:
                                                  const TextStyle(fontSize: 18),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                expense.category.label,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall,
                                              ),
                                              if (expense.note != null &&
                                                  expense.note!.isNotEmpty)
                                                Text(
                                                  expense.note!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color:
                                                            AppTheme.textMuted,
                                                        fontSize: 11,
                                                      ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),

                                      // Amount
                                      AccessibleAmount(
                                        amount: expense.amount,
                                        label:
                                            'Expense amount ${expense.amount.toStringAsFixed(0)} Tanzanian Shillings',
                                        currency: 'TZS',
                                        child: Text(
                                          '-${expense.amount.toStringAsFixed(0)} TZS',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppTheme.danger,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),

                            const SizedBox(height: AppSpacing.md),
                          ],
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ));
  }

  // ignore: unused_element
  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return AppTheme.accent;
      case ExpenseCategory.transport:
        return AppTheme.warn;
      case ExpenseCategory.academic:
        return AppTheme.accent2;
      case ExpenseCategory.personal:
        return const Color(0xFFA78BFA);
      default:
        return AppTheme.textMuted;
    }
  }

  // ignore: unused_element
  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$h:$minute $period';
  }

  Color _getStatusColor(double spent, double budget) {
    final percentage = spent / budget;
    if (percentage >= 1.0) return AppTheme.danger;
    if (percentage >= 0.8) return AppTheme.warn;
    return AppTheme.accent;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    } else if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    } else {
      return 'Mon, 20 Nov'; // Simplified for demo; use intl package in real app
    }
  }

  DateTime _parseDate(String dateStr) {
    if (dateStr == 'Today') return DateTime.now();
    if (dateStr == 'Yesterday') {
      return DateTime.now().subtract(const Duration(days: 1));
    }
    // Parse "Mon, 20 Nov" format (simplified)
    return DateTime(2024, 11, 20);
  }

  void _showExpenseOptions(BuildContext context, Expense expense) {
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Options',
              style: Theme.of(sheetContext).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(sheetContext);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Edit expense is coming soon'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              textColor: AppTheme.danger,
              iconColor: AppTheme.danger,
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDeleteExpense(context, expense);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteExpense(
      BuildContext context, Expense expense) async {
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Delete Expense'),
        content: Text(
          'Are you sure you want to delete this ${expense.amount.toStringAsFixed(0)} TZS expense?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.danger,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(expensesNotifierProvider.notifier)
          .deleteExpense(expense.id);
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Expense deleted successfully'),
          backgroundColor: AppTheme.accent,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to delete expense: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }
}
