import 'package:flutter_test/flutter_test.dart';
import 'package:learnerly_mobile/models/course.dart';

void main() {
  test('parses and serializes the course API response shape', () {
    final course = Course.fromJson({
      'id': 'api-course',
      'title': 'API Course',
      'subtitle': 'A course from the backend.',
      'category': 'Software Development',
      'level': 'Beginner',
      'color': '#6853E8',
      'attribution': 'Sample attribution',
      'lessons': [
        {
          'id': 'lesson-1',
          'title': 'Introduction',
          'video_id': 'video123',
          'duration': '10 min',
          'description': 'Lesson description',
        },
      ],
    });

    expect(course.id, 'api-course');
    expect(course.color.toARGB32(), 0xFF6853E8);
    expect(course.lessons.single.videoId, 'video123');
    expect(Course.fromJson(course.toJson()).attribution, 'Sample attribution');
  });
}
