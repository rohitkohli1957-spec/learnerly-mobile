import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/main.dart';

void main() {
  testWidgets('shows the guest learning dashboard and bottom navigation', (tester) async {
    await tester.pumpWidget(const LearnerlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Learnerly'), findsOneWidget);
    expect(find.text('Hello, learner 👋'), findsOneWidget);
    expect(find.text('Recommended courses'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore courses'), findsOneWidget);
    expect(find.text('Generative AI Foundations'), findsOneWidget);
  });
}
