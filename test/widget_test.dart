import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/app/main_shell.dart';

void main() {
  testWidgets('shows the guest learning dashboard and bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MainShell(completed: const {}, onComplete: (_) async {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learnerly'), findsOneWidget);
    expect(find.text('Hello, learner 👋'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recommended courses'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recommended courses'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore courses'), findsOneWidget);
    expect(find.text('Generative AI Foundations'), findsOneWidget);
  });
}
