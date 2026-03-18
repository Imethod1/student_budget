import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/models.dart';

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

/// Status Badge displaying the spending status
class StatusBadge extends StatelessWidget {
  final SpendingStatus status;

  const StatusBadge({Key? key, required this.status}) : super(key: key);

  Color get color {
    switch (status) {
      case SpendingStatus.safe:
        return AppTheme.accent;
      case SpendingStatus.caution:
        return AppTheme.warn;
      case SpendingStatus.danger:
        return AppTheme.danger;
    }
  }

  IconData get iconData {
    switch (status) {
      case SpendingStatus.safe:
        return Icons.check_circle;
      case SpendingStatus.caution:
        return Icons.warning_amber_rounded;
      case SpendingStatus.danger:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Alert Banner for warnings and info messages
class AlertBanner extends StatelessWidget {
  final String message;
  final AlertType type;
  final VoidCallback? onDismiss;

  const AlertBanner({
    Key? key,
    required this.message,
    required this.type,
    this.onDismiss,
  }) : super(key: key);

  Color get backgroundColor {
    switch (type) {
      case AlertType.warning:
        return AppTheme.warn.withValues(alpha: 0.12);
      case AlertType.danger:
        return AppTheme.danger.withValues(alpha: 0.12);
      case AlertType.info:
        return AppTheme.accent2.withValues(alpha: 0.12);
    }
  }

  Color get borderColor {
    switch (type) {
      case AlertType.warning:
        return AppTheme.warn.withValues(alpha: 0.3);
      case AlertType.danger:
        return AppTheme.danger.withValues(alpha: 0.3);
      case AlertType.info:
        return AppTheme.accent2.withValues(alpha: 0.3);
    }
  }

  Color get textColor {
    switch (type) {
      case AlertType.warning:
        return AppTheme.warn;
      case AlertType.danger:
        return AppTheme.danger;
      case AlertType.info:
        return AppTheme.accent2;
    }
  }

  IconData get icon {
    switch (type) {
      case AlertType.warning:
        return Icons.warning_amber_rounded;
      case AlertType.danger:
        return Icons.error_outline;
      case AlertType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 11,
                color: textColor,
                height: 1.5,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: AppSpacing.md),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(Icons.close, size: 18, color: textColor),
            ),
          ],
        ],
      ),
    );
  }
}

/// Progress Indicator Bar
class ProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final Color? color;
  final bool showPercentage;

  const ProgressBar({
    Key? key,
    required this.progress,
    this.color,
    this.showPercentage = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final fillColor = color ?? AppTheme.accent;
    final percentage = (progress * 100).toStringAsFixed(0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppTheme.border,
            valueColor: AlwaysStoppedAnimation<Color>(fillColor),
          ),
        ),
        if (showPercentage) ...[
          const SizedBox(height: 4),
          Text(
            '$percentage%',
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

/// Category Pill Button
class CategoryPill extends StatelessWidget {
  final ExpenseCategory category;
  final bool isSelected;
  final VoidCallback onPressed;

  const CategoryPill({
    Key? key,
    required this.category,
    required this.isSelected,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.accent.withValues(alpha: 0.1)
                : AppTheme.surface2,
            border: Border.all(
              color: isSelected ? AppTheme.accent : AppTheme.border,
              width: isSelected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _categoryIcon(category),
                size: 14,
                color: isSelected ? AppTheme.accent : AppTheme.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                category.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTheme.accent : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Category Card (for category balances on dashboard)
class CategoryCard extends StatelessWidget {
  final ExpenseCategory category;
  final double remaining;
  final double total;

  const CategoryCard({
    Key? key,
    required this.category,
    required this.remaining,
    required this.total,
  }) : super(key: key);

  Color get remainingColor {
    if (remaining <= 0) return AppTheme.danger;
    if (remaining < total * 0.2) return AppTheme.warn;
    return AppTheme.accent;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '${category.label} category: ${remaining.toStringAsFixed(0)} Tanzanian Shillings remaining of ${total.toStringAsFixed(0)}',
      button: false,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surface2,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                _categoryIcon(category),
                size: 18,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: Text(
                category.label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 3),
            ExcludeSemantics(
              child: Text(
                remaining.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: remainingColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            ExcludeSemantics(
              child: Text(
                'of ${total.toStringAsFixed(0)} TZS',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill Button for selection (duration, status filters, etc.)
class PillButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onPressed;

  const PillButton({
    Key? key,
    required this.label,
    required this.isSelected,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Opacity(
          opacity: isEnabled ? 1 : 0.55,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.accent.withValues(alpha: 0.15)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected ? AppTheme.accent : AppTheme.border,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppTheme.accent : AppTheme.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Numeric Keypad (for expense entry)
class NumericKeypad extends StatelessWidget {
  final Function(String) onInput;

  const NumericKeypad({Key? key, required this.onInput}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['000', '0', '⌫'],
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: keys.length * 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final row = index ~/ 3;
        final col = index % 3;
        final key = keys[row][col];

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => onInput(key),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface2,
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Center(
                child: Text(
                  key,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color:
                        key == '⌫' ? AppTheme.textMuted : AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Days Remaining Box (for dashboard weekly card)
class DaysRemainingBox extends StatelessWidget {
  final int daysRemaining;

  const DaysRemainingBox({Key? key, required this.daysRemaining})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            daysRemaining.toString(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppTheme.accent,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'days left',
            style: TextStyle(
              fontSize: 9,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Protected Funds Card
class ProtectedFundsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final double amount;
  final double floor;
  final double? totalBudget;
  final Color accentColor;
  final Color bgColor;

  const ProtectedFundsCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.amount,
    required this.floor,
    this.totalBudget,
    required this.accentColor,
    required this.bgColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final percentage = (totalBudget != null && totalBudget! > 0)
        ? ((amount / totalBudget!) * 100)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 28, color: accentColor),
                  Icon(
                    Icons.lock_outline,
                    size: 22,
                    color: const Color(0xFF000000).withValues(alpha: 0.4),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5,
                  textBaseline: TextBaseline.alphabetic,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                amount.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'TZS · ${percentage.toStringAsFixed(0)}% of total budget',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              ProgressBar(progress: 1.0, color: accentColor),
              const SizedBox(height: 3),
              Text(
                'Floor: ${floor.toStringAsFixed(0)} TZS minimum',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Wizard Progress Indicator
class WizardProgressIndicator extends StatelessWidget {
  final int currentStep; // 0-indexed
  final int totalSteps;

  const WizardProgressIndicator({
    Key? key,
    required this.currentStep,
    required this.totalSteps,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        totalSteps,
        (index) {
          final isDone = index < currentStep;
          final isActive = index == currentStep;

          return Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isDone
                    ? AppTheme.accent
                    : isActive
                        ? AppTheme.accent2
                        : AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        },
      ),
    );
  }
}
