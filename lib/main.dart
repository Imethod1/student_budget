import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'config/router.dart';
import 'services/api_client.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise the Dio client (sets base URL + auth interceptor).
  ApiClient.instance.init();

  // Initialize notification service
  await NotificationService.instance.initialize();

  runApp(
    const ProviderScope(
      child: StudentBudgetManagerApp(),
    ),
  );
}

class StudentBudgetManagerApp extends ConsumerWidget {
  const StudentBudgetManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Student Budget Manager',
      theme: AppTheme.darkTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
