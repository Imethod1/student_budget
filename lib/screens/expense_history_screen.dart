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
    final weeklyRatio =
        weeklyBudget > 0 ? (weeklyExpenses / weeklyBudget) : 0.0;

    // Filter expenses
    final filteredExpenses = _selectedFilter == null
        ? allExpenses
        : allExpenses.where((e) => e.category == _selectedFilter).toList();

    // Group by date
    final groupedByDate = <DateTime, List<Expense>>{};
    for (final expense in filteredExpenses) {
      final dateKey =
          DateTime(expense.date.year, expense.date.month, expense.date.day);
      groupedByDate.putIfAbsent(dateKey, () => []).add(expense);
    }

    // Sort dates (newest first)
    final sortedDates = groupedByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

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
                              '${(weeklyRatio * 100).toStringAsFixed(0)}%',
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
                          progress: weeklyRatio,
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
                        PillButton(
                          label: 'All',
                          isSelected: _selectedFilter == null,
                          onPressed: () {
                            setState(() => _selectedFilter = null);
                          },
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
                            child: PillButton(
                              label: category.label,
                              isSelected: isSelected,
                              onPressed: () {
                                setState(() => _selectedFilter = category);
                              },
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
                        final dateLabel = _formatDate(dateStr);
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
                                    dateLabel,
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
                                    label: 'Total expenses for $dateLabel',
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
                              return Container(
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
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          AccessibleIcon(
                                            icon: _categoryIcon(
                                              expense.category,
                                            ),
                                            label: expense.category.label,
                                            child: Icon(
                                              _categoryIcon(expense.category),
                                              size: 18,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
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
                                                          color: AppTheme
                                                              .textMuted,
                                                          fontSize: 11,
                                                        ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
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
                                    IconButton(
                                      onPressed: () =>
                                          _showExpenseOptions(context, expense),
                                      icon: const Icon(
                                        Icons.more_horiz,
                                        size: 18,
                                        color: AppTheme.textMuted,
                                      ),
                                      tooltip: 'Expense actions',
                                    ),
                                  ],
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
    if (budget <= 0) return AppTheme.textMuted;
    final percentage = spent / budget;
    if (percentage >= 1.0) return AppTheme.danger;
    if (percentage >= 0.8) return AppTheme.warn;
    return AppTheme.accent;
  }

  IconData _categoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant_outlined;
      case ExpenseCategory.transport:
        return Icons.directions_bus_outlined;
      case ExpenseCategory.academic:
        return Icons.menu_book_outlined;
      case ExpenseCategory.personal:
        return Icons.person_outline;
      case ExpenseCategory.other:
        return Icons.category_outlined;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final normalized = DateTime(date.year, date.month, date.day);

    if (normalized == DateTime(now.year, now.month, now.day)) {
      return 'Today';
    }

    if (normalized ==
        DateTime(yesterday.year, yesterday.month, yesterday.day)) {
      return 'Yesterday';
    }

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
      'Dec',
    ];

    return '${weekdays[normalized.weekday - 1]}, ${normalized.day} ${months[normalized.month - 1]}';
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
              onTap: () async {
                Navigator.pop(sheetContext);

                final updated =
                    await context.push<bool>('/edit-expense', extra: expense);

                if (!mounted || updated != true) return;

                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Expense updated successfully'),
                    backgroundColor: AppTheme.accent,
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
