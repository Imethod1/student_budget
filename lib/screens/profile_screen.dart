import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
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

    // Write to a temp file then share / save via the OS share sheet.
    try {
      final dir = await getTemporaryDirectory();
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(RegExp(r'[:\.]'), '-');
      final file = File('${dir.path}/budget_export_$timestamp.json');
      await file.writeAsString(jsonData);

      final result = await Share.shareXFiles(
        [
          XFile(file.path,
              mimeType: 'application/json',
              name: 'budget_export_$timestamp.json')
        ],
        subject: 'Student Budget Export',
      );

      if (!mounted) return;
      if (result.status == ShareResultStatus.success ||
          result.status == ShareResultStatus.dismissed) {
        // Dismissed is not an error – user closed the share sheet intentionally.
        return;
      }
      // Unexpected status – fall through to clipboard fallback.
      throw Exception('Share result: ${result.status}');
    } catch (e) {
      // Fallback: copy JSON to clipboard (useful on platforms where
      // share_plus cannot write temp files, e.g. web).
      await Clipboard.setData(ClipboardData(text: jsonData));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Export copied to clipboard (share unavailable)'),
        ),
      );
    }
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

  Future<void> _showSemesterLengthDialog(int currentWeeks) async {
    final controller = TextEditingController(text: currentWeeks.toString());

    final selectedWeeks = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Default Semester Length'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set how many weeks your semester usually has.'),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'e.g. 15',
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
              if (parsed == null || parsed < 4 || parsed > 52) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid value (4 - 52 weeks).'),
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

    await ref
        .read(semesterWeeksProvider.notifier)
        .setSemesterWeeks(selectedWeeks);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Default semester set to $selectedWeeks weeks.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final currentBudget = ref.watch(currentBudgetProvider);
    final themeMode = ref.watch(themeModeProvider);
    final semesterWeeks = ref.watch(semesterWeeksProvider);

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Not logged in')),
      );
    }

    final nameParts = currentUser.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final initials = (nameParts.isEmpty
            ? 'U'
            : nameParts.take(2).map((part) => part[0]).join())
        .toUpperCase();

    return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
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
                                      color: (currentBudget != null
                                              ? AppTheme.accent
                                              : AppTheme.warn)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      currentBudget != null
                                          ? '✓ Active Budget'
                                          : 'No Active Budget',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: currentBudget != null
                                            ? AppTheme.accent
                                            : AppTheme.warn,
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

                  _buildSectionHeader(context, 'Appearance'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.phone_android, size: 16),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined, size: 16),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined, size: 16),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(selection.first);
                          },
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
                    icon: Icons.tune,
                    title: 'Edit Budget Setup',
                    subtitle: 'Adjust money, duration, costs',
                    onTap: () => context.push('/budget-settings'),
                  ),
                  _buildNavTile(
                    icon: Icons.calendar_month_outlined,
                    title: 'Semester Length',
                    subtitle: '$semesterWeeks weeks (default for new budgets)',
                    onTap: () => _showSemesterLengthDialog(semesterWeeks),
                  ),
                  _buildNavTile(
                    icon: Icons.shield_outlined,
                    title: 'Protection Floors',
                    subtitle: 'Manage emergency & savings floors',
                    onTap: () => context.push('/protection-floors'),
                  ),
                  _buildNavTile(
                    icon: Icons.savings_outlined,
                    title: 'Add Future Income',
                    subtitle: 'Plan for additional money next semester',
                    onTap: () => context.push('/future-income'),
                  ),

                  const SizedBox(height: 24),
                  // System Section
                  _buildSectionHeader(context, 'System'),
                  const SizedBox(height: 12),
                  if (currentUser.isAdmin)
                    _buildNavTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: 'Admin Panel',
                      subtitle: 'View system stats and users',
                      onTap: () => context.push('/admin'),
                    ),
                  _buildNavTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Test Notifications',
                    subtitle: 'Send a test budget alert',
                    onTap: () async {
                      await NotificationService.instance.showBudgetWarning(
                        title: 'Test Alert',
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
                    icon: Icons.password_outlined,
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
                    icon: Icons.ios_share_outlined,
                    title: 'Export Data',
                    subtitle: 'Download your budget & expenses',
                    onTap: _exportData,
                  ),
                  _buildNavTile(
                    icon: Icons.logout_rounded,
                    iconColor: AppTheme.danger,
                    title: 'Log Out',
                    titleColor: AppTheme.danger,
                    subtitle: 'Sign out from this device',
                    trailingColor: AppTheme.danger,
                    onTap: () => _showLogoutDialog(context),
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
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppTheme.textMuted,
    Color titleColor = AppTheme.textPrimary,
    Color trailingColor = AppTheme.textMuted,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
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
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: titleColor,
                          ),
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
              Icon(
                Icons.chevron_right,
                color: trailingColor,
                size: 20,
              ),
            ],
          ),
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
