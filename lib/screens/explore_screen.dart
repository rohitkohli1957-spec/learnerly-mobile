import 'package:flutter/material.dart';

import '../models/course.dart';
import '../widgets/course_tile.dart';
import 'course_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.courses,
    required this.completed,
    required this.onComplete,
  });

  final Set<String> completed;
  final List<Course> courses;
  final Future<void> Function(String) onComplete;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered =
        widget.courses
            .where(
              (course) => '${course.title} ${course.category} ${course.level}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
            )
            .toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),
        const Text(
          'Explore courses',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Find your next skill to build.',
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 19),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search courses or topics',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 18),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: Text('No courses match that search.')),
          )
        else
          ...filtered.map(
            (course) => CourseTile(
              course: course,
              completed: widget.completed,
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
            allCourses: widget.courses,
            completed: widget.completed,
            onComplete: widget.onComplete,
          ),
    ),
  );
}
