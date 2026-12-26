import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padhai_mobile/app/main_shell.dart';
import 'package:padhai_mobile/models/course.dart';

void main() {
  testWidgets('shows the guest learning dashboard and bottom navigation', (
    tester,
  ) async {
    final courses = <Course>[
      const Course(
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

    expect(find.text('Padhai'), findsOneWidget);
    expect(find.text('Welcome, Guest learner 👋'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recommended courses'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recommended courses'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore Courses'), findsOneWidget);
    expect(find.text('API Course'), findsOneWidget);
  });

  testWidgets('shows the authenticated display name in the greeting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MainShell(
          profile: const {'display_name': 'Aarav'},
          courses: const [],
          completed: const {},
          onComplete: (_, __) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Aarav 👋'), findsOneWidget);
  });
}
