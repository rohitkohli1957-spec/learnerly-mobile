import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/app/main_shell.dart';
import 'package:learnerly_mobile/models/course.dart';

void main() {
  testWidgets('shows the guest learning dashboard and bottom navigation', (
    tester,
  ) async {
    const courses = [
      Course(
        'api-course',
        'API Course',
        'A course from the API.',
        'Software Development',
        'Beginner',
        Colors.deepPurple,
        [Lesson('lesson-1', 'Introduction', 'video123', '10 min')],
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: MainShell(
          courses: courses,
          completed: const {},
          onComplete: (_, __) async {},
        ),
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
    expect(find.text('API Course'), findsOneWidget);
  });
}
