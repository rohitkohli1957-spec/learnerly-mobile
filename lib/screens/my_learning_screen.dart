import 'package:flutter/material.dart';

import '../models/course.dart';
import '../widgets/course_tile.dart';
import 'course_details_screen.dart';

class MyLearningScreen extends StatelessWidget {
  const MyLearningScreen({
    super.key,
    required this.courses,
    required this.completed,
    required this.onComplete,
  });

  final Set<String> completed;
  final List<Course> courses;
  final Future<void> Function(String) onComplete;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 8),
      const Text(
        'My learning',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: -.7,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        '${completed.length} lessons completed. Keep your momentum going.',
        style: TextStyle(color: Colors.grey.shade700),
      ),
      const SizedBox(height: 20),
      ...courses.map(
        (course) => CourseTile(
          course: course,
          completed: completed,
          onTap: () => _openCourse(context, course),
        ),
      ),
    ],
  );

  void _openCourse(BuildContext context, Course course) => Navigator.push(
    context,
    MaterialPageRoute(
      builder:
          (_) => CourseDetailsScreen(
            course: course,
            allCourses: courses,
            completed: completed,
            onComplete: onComplete,
          ),
    ),
  );
}
