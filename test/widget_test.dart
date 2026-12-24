import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:learnerly_mobile/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('shows the guest learning dashboard and bottom navigation', (tester) async {
    await tester.pumpWidget(const LearnerlyApp());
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
