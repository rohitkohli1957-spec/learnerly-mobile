import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/main.dart';

void main() {
  testWidgets('shows the Learnerly home screen and updates progress',
      (tester) async {
    await tester.pumpWidget(const LearnerlyApp());

    expect(find.text('Learnerly'), findsOneWidget);
    expect(find.text('Your learning journey starts here'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('Complete a sample lesson'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });
}
