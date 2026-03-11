import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/notification_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _weeklyAlerts = true;
  bool _overspendWarnings = true;
  bool _emailNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    setState(() {
      _weeklyAlerts = NotificationService.instance.weeklyAlertsEnabled;
      _overspendWarnings =
          NotificationService.instance.overspendWarningsEnabled;
    });
  }

  Future<void> _exportData() async {
    final currentUser = ref.read(currentUserProvider);
    final budget = ref.read(currentBudgetProvider);
    final expenses = ref.read(allExpensesProvider);

    if (currentUser == null) return;

    final payload = {
      'exported_at': DateTime.now().toIso8601String(),
      'user': {
        'id': currentUser.id,
        'name': currentUser.fullName,
        'email': currentUser.email,
      },
      'budget': budget == null ? null : _budgetToJson(budget),
      'expenses': expenses.map(_expenseToJson).toList(),
      'summary': {
        'total_expenses': ref.read(totalExpensesProvider),
        'current_week_expenses': ref.read(currentWeekExpensesProvider),
        'total_remaining': ref.read(totalRemainingProvider),
      },
    };

    final jsonData = const JsonEncoder.withIndent('  ').convert(payload);
    await Clipboard.setData(ClipboardData(text: jsonData));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export data copied to clipboard as JSON'),
      ),
    );
  }

  Map<String, dynamic> _budgetToJson(Budget budget) {
    return {
      'id': budget.id,
      'user_id': budget.userId,
      'total_money': budget.totalMoney,
      'duration_weeks': budget.durationWeeks,
      'savings_rate': budget.savingsRate,
      'emergency_rate': budget.emergencyRate,
      'savings_floor': budget.savingsFloor,
      'emergency_floor': budget.emergencyFloor,
      'savings_total': budget.savingsTotal,
      'emergency_total': budget.emergencyTotal,
      'spendable_money': budget.spendableMoney,
      'weekly_budget': budget.weeklyBudget,
      'start_date': budget.startDate.toIso8601String(),
      'end_date': budget.endDate.toIso8601String(),
      'future_income': budget.futureIncomeAmount,
      'future_income_week': budget.futureIncomeWeek,
      'future_income_certainty': budget.futureIncomeCertainty,
      'is_feasible': budget.isFeasible,
      'created_at': budget.createdAt.toIso8601String(),
      'category_allocations': budget.categoryAllocations,
    };
  }

  Map<String, dynamic> _expenseToJson(Expense expense) {
    return {
      'id': expense.id,
      'budget_id': expense.budgetId,
      'amount': expense.amount,
      'category': expense.category.name,
      'note': expense.note,
      'date': expense.date.toIso8601String(),
      'week_number': expense.weekNumber,
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Not logged in')),
      );
    }

    final initials = currentUser.fullName
        .split(' ')
        .map((e) => e[0])
        .join()
        .toUpperCase()
        .substring(0, 2);

    return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inline title row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Profile',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontFamily: 'Fraunces',
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.notifications_outlined,
                              color: AppTheme.textMuted, size: 22),
                          SizedBox(width: 12),
                          Icon(Icons.bolt, color: AppTheme.warn, size: 22),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // User Profile Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Avatar
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: AppGradients.accentGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.bgPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // User Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentUser.fullName,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentUser.email,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppTheme.textMuted,
                                          fontSize: 11,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accent
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      '✓ Active Budget',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Notifications Section
                  _buildSectionHeader(context, 'Notifications'),
                  const SizedBox(height: 12),
                  _buildToggleTile(
                    label: 'Weekly Spending Alerts',
                    subtitle: 'Get a weekly reminder notification',
                    value: _weeklyAlerts,
                    onChanged: (val) async {
                      await NotificationService.instance
                          .setWeeklyAlertsEnabled(val);
                      setState(() => _weeklyAlerts = val);
                    },
                  ),
                  _buildToggleTile(
                    label: 'Overspend Warnings',
                    subtitle: 'Enable instant alerts and daily reminders',
                    value: _overspendWarnings,
                    onChanged: (val) async {
                      await NotificationService.instance
                          .setOverspendWarningsEnabled(val);
                      setState(() => _overspendWarnings = val);
                    },
                  ),
                  _buildToggleTile(
                    label: 'Email Notifications',
                    subtitle: 'Send summaries to your email',
                    value: _emailNotifications,
                    onChanged: (val) {
                      setState(() => _emailNotifications = val);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Budget Section
                  _buildSectionHeader(context, 'Budget'),
                  const SizedBox(height: 12),
                  _buildNavTile(
                    leading: '⚙️',
                    title: 'Edit Budget Setup',
                    subtitle: 'Adjust money, duration, costs',
                    onTap: () => context.push('/budget-settings'),
                  ),
                  _buildNavTile(
                    leading: '🛡️',
                    title: 'Protection Floors',
                    subtitle: 'Manage emergency & savings floors',
                    onTap: () => context.push('/protection-floors'),
                  ),
                  _buildNavTile(
                    leading: '💰',
                    title: 'Add Future Income',
                    subtitle: 'Plan for additional money next semester',
                    onTap: () => context.push('/future-income'),
                  ),

                  const SizedBox(height: 24),
                  // System Section
                  _buildSectionHeader(context, 'System'),
                  const SizedBox(height: 12),
                  _buildNavTile(
                    leading: '🔧',
                    title: 'Admin Panel',
                    subtitle: 'View system stats and users',
                    onTap: () => context.push('/admin'),
                  ),
                  _buildNavTile(
                    leading: '🔔',
                    title: 'Test Notifications',
                    subtitle: 'Send a test budget alert',
                    onTap: () async {
                      await NotificationService.instance.showBudgetWarning(
                        title: '⚠️ Test Alert',
                        message: 'This is a test notification!',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Test notification sent!')),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 24),
                  // Account Section
                  _buildSectionHeader(context, 'Account'),
                  const SizedBox(height: 12),
                  _buildNavTile(
                    leading: '🔑',
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    onTap: () {
                      // TODO: Navigate to change password
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Navigate to Change Password'),
                        ),
                      );
                    },
                  ),
                  _buildNavTile(
                    leading: '📤',
                    title: 'Export Data',
                    subtitle: 'Download your budget & expenses',
                    onTap: _exportData,
                  ),
                  GestureDetector(
                    onTap: () {
                      _showLogoutDialog(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '🚪',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Log Out',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: AppTheme.danger),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Sign out from this device',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppTheme.textMuted,
                                        fontSize: 11,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppTheme.danger,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Footer
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'App Version 1.0.0',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textMuted,
                                    fontSize: 11,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Budget Manager © 2024',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color:
                                    AppTheme.textMuted.withValues(alpha: 0.7),
                                fontSize: 10,
                              ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall,
    );
  }

  Widget _buildToggleTile({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.accent,
            inactiveTrackColor: AppTheme.border,
          ),
        ],
      ),
    );
  }

  Widget _buildNavTile({
    required String leading,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Text(
              leading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Log Out?'),
        content: const Text(
          'Are you sure you want to log out? You\'ll need to log in again to access your budget.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.danger,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}
