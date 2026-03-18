import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../models/models.dart';

class AdminExpenseLogScreen extends ConsumerStatefulWidget {
  const AdminExpenseLogScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminExpenseLogScreen> createState() =>
      _AdminExpenseLogScreenState();
}

class _AdminExpenseLogScreenState extends ConsumerState<AdminExpenseLogScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(allExpensesProvider);
    final budget = ref.watch(currentBudgetProvider);

    // Filter by category
    final filtered = _selectedCategory == 'All'
        ? expenses
        : expenses.where((e) => e.category.label == _selectedCategory).toList();

    // Sort by date descending
    final sorted = [...filtered]..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Expense Log'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Category Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                _buildCategoryChip('All', _selectedCategory == 'All'),
                ...ExpenseCategory.values
                    .where((cat) => cat != ExpenseCategory.other)
                    .map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.xs),
                        child: _buildCategoryChip(
                            cat.label, _selectedCategory == cat.label),
                      ),
                    ),
              ],
            ),
          ),

          // Summary Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Spent',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      Text(
                        '${filtered.fold(0.0, (sum, e) => sum + e.amount).toStringAsFixed(0)} TZS',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.danger,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Average / Expense',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      Text(
                        filtered.isEmpty
                            ? '0 TZS'
                            : '${(filtered.fold(0.0, (sum, e) => sum + e.amount) / filtered.length).toStringAsFixed(0)} TZS',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Count',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      Text(
                        '${filtered.length}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Expense List
          Expanded(
            child: sorted.isEmpty
                ? Center(
                    child: Text(
                      _selectedCategory == 'All'
                          ? 'No expenses yet'
                          : 'No $_selectedCategory expenses',
                      style: const TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: sorted.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final expense = sorted[index];
                      return _buildExpenseRow(expense, budget);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedCategory = label),
      backgroundColor: AppTheme.surface2,
      selectedColor: AppTheme.accent.withValues(alpha: 0.2),
      side: BorderSide(
        color: isSelected ? AppTheme.accent : AppTheme.border,
        width: isSelected ? 1.5 : 1,
      ),
    );
  }

  Widget _buildExpenseRow(Expense expense, Budget? budget) {
    // Calculate which week this falls into
    final week = expense.weekNumber ?? 1;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _categoryIcon(expense.category),
                        size: 15,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        expense.category.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (expense.note != null && expense.note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        expense.note!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                '${expense.amount.toStringAsFixed(0)} TZS',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Week $week',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
}
