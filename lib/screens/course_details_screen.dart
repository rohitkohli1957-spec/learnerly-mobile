import 'package:flutter/material.dart';

import '../models/course.dart';
import 'lesson_player_screen.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({
    super.key,
    required this.course,
    required this.completed,
    required this.onComplete,
  });

  final Course course;
  final Set<String> completed;
  final Future<void> Function(String) onComplete;

  @override
  Widget build(BuildContext context) {
    final count =
        course.lessons.where((lesson) => completed.contains(lesson.id)).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Course details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            height: 165,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [course.color, course.color.withValues(alpha: .72)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 15,
                  top: 12,
                  child: Icon(
                    Icons.auto_stories_rounded,
                    size: 112,
                    color: Colors.white.withValues(alpha: .13),
                  ),
                ),
                const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white,
                    size: 68,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            course.category.toUpperCase(),
            style: TextStyle(
              color: course.color,
              letterSpacing: 1,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            course.title,
            style: const TextStyle(
              fontSize: 27,
              height: 1.12,
              fontWeight: FontWeight.w900,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            course.subtitle,
            style: TextStyle(color: Colors.grey.shade700, height: 1.45),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              _InfoPill(
                icon: Icons.signal_cellular_alt_rounded,
                text: course.level,
              ),
              _InfoPill(
                icon: Icons.play_lesson_outlined,
                text: '${course.lessons.length} lessons',
              ),
              _InfoPill(
                icon: Icons.check_circle_outline_rounded,
                text: '$count done',
              ),
            ],
          ),
          const SizedBox(height: 23),
          const Text(
            'Course content',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 9),
          ...course.lessons.asMap().entries.map((entry) {
            final lesson = entry.value;
            final isDone = completed.contains(lesson.id);
            return Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: CircleAvatar(
                  backgroundColor:
                      isDone
                          ? const Color(0xFFE7F6ED)
                          : course.color.withValues(alpha: .11),
                  child: Icon(
                    isDone ? Icons.check_rounded : Icons.play_arrow_rounded,
                    color: isDone ? const Color(0xFF26834A) : course.color,
                  ),
                ),
                title: Text(
                  lesson.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'Lesson ${entry.key + 1}  •  ${lesson.duration}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => LessonPlayerScreen(
                              course: course,
                              lesson: lesson,
                              onComplete: onComplete,
                            ),
                      ),
                    ),
              ),
            );
          }),
          if (course.attribution.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                course.attribution,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 15),
    label: Text(
      text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    backgroundColor: Colors.white,
    side: BorderSide.none,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
