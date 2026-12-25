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
    this.onEnroll,
    this.enrolledCourseIds = const {},
  });

  final Set<String> completed;
  final List<Course> courses;
  final Future<void> Function(String, String) onComplete;
  final Future<void> Function(String)? onEnroll;
  final Set<String> enrolledCourseIds;

  @override
  Widget build(BuildContext context) {
    final enrolled = courses.where((course) => enrolledCourseIds.isEmpty || enrolledCourseIds.contains(course.id)).toList();
    return ListView(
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
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE8FF),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFF241B7A),
              child: Icon(Icons.auto_stories_rounded, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Keep your momentum', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Continue one lesson today to reach your goal.', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
      const SizedBox(height: 22),
      const Text('In progress', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      ...enrolled.map(
        (course) => CourseTile(
          course: course,
          completed: completed,
          onTap: () => _openCourse(context, course),
        ),
      ),
    ],
  );
  }

  void _openCourse(BuildContext context, Course course) => Navigator.push(
    context,
    MaterialPageRoute(
      builder:
          (_) => CourseDetailsScreen(
            course: course,
            allCourses: courses,
            completed: completed,
            onComplete: onComplete,
            onEnroll: onEnroll,
          ),
    ),
  );
}
