import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';

/// Service for managing local budget alert notifications.
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _initialized = false;
  bool _weeklyAlertsEnabled = true;
  bool _overspendWarningsEnabled = true;

  static const _weeklyAlertsKey = 'notifications_weekly_alerts';
  static const _overspendWarningsKey = 'notifications_overspend_warnings';
  static const _dailyReminderId = 2001;
  static const _weeklyReminderId = 2002;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for iOS
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }

    await _loadPreferences();
    await syncScheduledReminders();

    _initialized = true;
  }

  Future<void> _loadPreferences() async {
    final weekly = await _storage.read(key: _weeklyAlertsKey);
    final overspend = await _storage.read(key: _overspendWarningsKey);

    _weeklyAlertsEnabled = weekly != 'false';
    _overspendWarningsEnabled = overspend != 'false';
  }

  bool get weeklyAlertsEnabled => _weeklyAlertsEnabled;
  bool get overspendWarningsEnabled => _overspendWarningsEnabled;

  Future<void> setWeeklyAlertsEnabled(bool value) async {
    _weeklyAlertsEnabled = value;
    await _storage.write(key: _weeklyAlertsKey, value: value.toString());
    await syncScheduledReminders();
  }

  Future<void> setOverspendWarningsEnabled(bool value) async {
    _overspendWarningsEnabled = value;
    await _storage.write(
      key: _overspendWarningsKey,
      value: value.toString(),
    );
    await syncScheduledReminders();
  }

  Future<void> syncScheduledReminders() async {
    if (_weeklyAlertsEnabled) {
      await scheduleWeeklySummaryReminder();
    } else {
      await cancelWeeklySummaryReminder();
    }

    if (_overspendWarningsEnabled) {
      await scheduleDailyBudgetReminder();
    } else {
      await cancelDailyBudgetReminder();
    }
  }

  Future<void> scheduleDailyBudgetReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'daily_budget_reminders',
      'Daily Budget Reminders',
      channelDescription: 'Daily reminders to track your spending',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.cancel(_dailyReminderId);
    await _notifications.periodicallyShow(
      _dailyReminderId,
      'Daily Budget Check',
      'Log today\'s expenses to stay on track.',
      RepeatInterval.daily,
      details,
      payload: 'daily_budget_check',
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> scheduleWeeklySummaryReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'weekly_budget_reminders',
      'Weekly Budget Reminders',
      channelDescription: 'Weekly reminders to review spending',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.cancel(_weeklyReminderId);
    await _notifications.periodicallyShow(
      _weeklyReminderId,
      'Weekly Budget Summary',
      'Review this week\'s spending and adjust next week\'s plan.',
      RepeatInterval.weekly,
      details,
      payload: 'weekly_budget_summary',
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelDailyBudgetReminder() async {
    await _notifications.cancel(_dailyReminderId);
  }

  Future<void> cancelWeeklySummaryReminder() async {
    await _notifications.cancel(_weeklyReminderId);
  }

  Future<void> cancelAllScheduledReminders() async {
    await cancelDailyBudgetReminder();
    await cancelWeeklySummaryReminder();
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap (e.g., navigate to specific screen)
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Show a budget warning notification
  Future<void> showBudgetWarning({
    required String title,
    required String message,
    ExpenseCategory? category,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      channelDescription: 'Notifications for budget warnings and overspending',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      0, // Notification ID
      title,
      message,
      details,
      payload: category?.toString(),
    );
  }

  /// Show weekly summary notification
  Future<void> showWeeklySummary({
    required double spent,
    required double budget,
    required SpendingStatus status,
  }) async {
    if (!_weeklyAlertsEnabled) return;

    final percentage = (spent / budget * 100).toStringAsFixed(0);
    final emoji = status == SpendingStatus.safe
        ? '✅'
        : status == SpendingStatus.caution
            ? '⚠️'
            : '🚨';

    await showBudgetWarning(
      title: '$emoji Weekly Budget Summary',
      message:
          'You\'ve spent ${spent.toStringAsFixed(0)} TZS ($percentage%) of your ${budget.toStringAsFixed(0)} TZS weekly budget.',
    );
  }

  /// Check spending thresholds and trigger notifications if needed
  Future<void> checkAndNotify({
    required Budget budget,
    required Map<ExpenseCategory, CategorySummary> categorySummaries,
    required double weeklySpent,
    required double weeklyBudget,
  }) async {
    if (!_weeklyAlertsEnabled && !_overspendWarningsEnabled) return;

    // Check weekly budget threshold (80%)
    if (_overspendWarningsEnabled &&
        weeklySpent > weeklyBudget * 0.8 &&
        weeklySpent <= weeklyBudget) {
      await showBudgetWarning(
        title: '⚠️ Weekly Budget Alert',
        message:
            'You\'ve used ${(weeklySpent / weeklyBudget * 100).toStringAsFixed(0)}% of your weekly budget. Slow down to stay on track!',
      );
    }

    // Check if weekly budget exceeded
    if (_overspendWarningsEnabled && weeklySpent > weeklyBudget) {
      await showBudgetWarning(
        title: '🚨 Weekly Budget Exceeded',
        message:
            'You\'ve exceeded your weekly budget by ${(weeklySpent - weeklyBudget).toStringAsFixed(0)} TZS!',
      );
    }

    // Check category budgets
    if (!_overspendWarningsEnabled) return;

    for (final entry in categorySummaries.entries) {
      final category = entry.key;
      final summary = entry.value;

      if (summary.totalSpent > summary.allocated * 0.9 &&
          summary.totalSpent <= summary.allocated) {
        await showBudgetWarning(
          title: '⚠️ ${category.label} Budget Alert',
          message:
              'You\'ve used ${(summary.totalSpent / summary.allocated * 100).toStringAsFixed(0)}% of your ${category.label} budget.',
          category: category,
        );
      }

      if (summary.totalSpent > summary.allocated) {
        await showBudgetWarning(
          title: '🚨 ${category.label} Budget Exceeded',
          message:
              'You\'ve exceeded your ${category.label} budget by ${(summary.totalSpent - summary.allocated).toStringAsFixed(0)} TZS!',
          category: category,
        );
      }
    }
  }

  /// Schedule daily budget check at 8 PM
  Future<void> scheduleDailyCheck() async {
    await scheduleDailyBudgetReminder();
  }
}
