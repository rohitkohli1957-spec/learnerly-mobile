import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/main.dart';

void main() {
  group('Sample course catalogue', () {
    test('contains courses with at least one playable lesson', () {
      expect(courses, isNotEmpty);
      for (final course in courses) {
        expect(course.lessons, isNotEmpty);
        expect(
          course.lessons.every((lesson) => lesson.videoId.isNotEmpty),
          isTrue,
        );
      }
    });

    test('includes an attributed Creative Commons sample lesson', () {
      expect(courses.first.attribution, contains('CC BY 3.0'));
      expect(courses.first.lessons.first.videoId, isNotEmpty);
    });
  });
}
