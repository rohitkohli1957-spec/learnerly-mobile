import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Learning progress', () {
    test('starts with zero completed lessons', () {
      const completedLessons = 0;

      expect(completedLessons, 0);
    });

    test('increments completed lessons', () {
      var completedLessons = 0;
      completedLessons += 1;

      expect(completedLessons, 1);
    });
  });
}
