import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/models.dart';

/// Spending insight card with icon, title, and description
class InsightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color? accentColor;
  final VoidCallback? onTap;

  const InsightCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
    this.accentColor,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor ?? AppTheme.border,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: accentColor ?? AppTheme.textPrimary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: accentColor ?? AppTheme.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Comparison metric (e.g., "vs Last Week")
class ComparisonMetric extends StatelessWidget {
  final String label;
  final double currentValue;
  final double previousValue;
  final String unit;

  const ComparisonMetric({
    Key? key,
    required this.label,
    required this.currentValue,
    required this.previousValue,
    this.unit = 'TZS',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final difference = currentValue - previousValue;
    final percentageChange = previousValue > 0
        ? (difference / previousValue * 100).toStringAsFixed(0)
        : '0';
    final isIncrease = difference > 0;
    final isDecrease = difference < 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currentValue.toStringAsFixed(0),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                isIncrease
                    ? Icons.arrow_upward
                    : isDecrease
                        ? Icons.arrow_downward
                        : Icons.horizontal_rule,
                size: 14,
                color: isIncrease
                    ? AppTheme.danger
                    : isDecrease
                        ? AppTheme.accent
                        : AppTheme.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                '${isIncrease ? '+' : ''}$percentageChange% vs last ${label.toLowerCase()}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isIncrease
                      ? AppTheme.danger
                      : isDecrease
                          ? AppTheme.accent
                          : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Top spending category indicator
class TopSpendingCategory extends StatelessWidget {
  final ExpenseCategory category;
  final double amount;
  final double percentage;

  const TopSpendingCategory({
    Key? key,
    required this.category,
    required this.amount,
    required this.percentage,
  }) : super(key: key);

  IconData get _categoryIcon {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accent.withValues(alpha: 0.2),
            AppTheme.accent2.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _categoryIcon,
              size: 28,
              color: AppTheme.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top Spending Category',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${amount.toStringAsFixed(0)} TZS (${percentage.toStringAsFixed(0)}%)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Savings projection widget
class SavingsProjection extends StatelessWidget {
  final double projectedSavings;
  final int weeksRemaining;
  final bool onTrack;

  const SavingsProjection({
    Key? key,
    required this.projectedSavings,
    required this.weeksRemaining,
    required this.onTrack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: onTrack
            ? AppTheme.accent.withValues(alpha: 0.1)
            : AppTheme.warn.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: onTrack ? AppTheme.accent : AppTheme.warn,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                onTrack ? Icons.trending_up : Icons.warning_amber,
                color: onTrack ? AppTheme.accent : AppTheme.warn,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Semester End Projection',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onTrack ? AppTheme.accent : AppTheme.warn,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            projectedSavings >= 0
                ? 'Projected Savings: ${projectedSavings.toStringAsFixed(0)} TZS'
                : 'Projected Deficit: ${(-projectedSavings).toStringAsFixed(0)} TZS',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '$weeksRemaining weeks remaining · ${onTrack ? 'On track' : 'Adjust spending'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ),
    );
  }
}
