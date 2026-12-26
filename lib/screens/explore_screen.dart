import 'package:flutter/material.dart';

import '../models/course.dart';
import '../widgets/course_tile.dart';
import 'course_details_screen.dart';
import '../widgets/course_horizontal_card.dart';
import '../widgets/section_heading.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.courses,
    required this.completed,
    required this.onComplete,
    this.onEnroll,
  });

  final Set<String> completed;
  final List<Course> courses;
  final Future<void> Function(String, String) onComplete;
  final Future<void> Function(String)? onEnroll;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final filtered =
        widget.courses
            .where(
              (course) =>
                  (_category == 'All' || course.category.contains(_category)) &&
                  '${course.title} ${course.category} ${course.level}'
                      .toLowerCase()
                      .contains(_query.toLowerCase()),
            )
            .toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Explore Courses',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.7),
            ),
            Text('${widget.courses.length * 30}+ courses', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 15),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search courses, skills, instructors...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeading('Trending & Recommended'),
        const SizedBox(height: 10),
        if (filtered.isNotEmpty)
          SizedBox(height: 315, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: filtered.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, index) => CourseHorizontalCard(course: filtered[index], onTap: () => _openCourse(context, filtered[index])))),
        const SizedBox(height: 22),
        const SectionHeading('All courses'),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', 'AI & Data', 'Flutter & Mobile', 'Product', 'Cloud']
                .map(
                  (label) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _category == label,
                      onSelected: (_) => setState(() => _category = label),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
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
            onEnroll: widget.onEnroll,
          ),
    ),
  );
}
