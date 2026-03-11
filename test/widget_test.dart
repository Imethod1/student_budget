import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_budget_manager/main.dart';

void main() {
  testWidgets('App boots with ProviderScope', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: StudentBudgetManagerApp(),
      ),
    );

    expect(find.byType(StudentBudgetManagerApp), findsOneWidget);
  });
}
