import 'package:flutter/material.dart';

import '../models/course.dart';
import '../theme/app_theme.dart';
import '../widgets/course_horizontal_card.dart';
import '../widgets/section_heading.dart';
import 'course_details_screen.dart';
import 'lesson_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.courses,
    this.recommendedCourses = const [],
    this.trendingCourses = const [],
    this.recentCourses = const [],
    this.enrollments = const [],
    required this.profile,
    required this.completed,
    required this.onComplete,
    this.onEnroll,
    required this.onExplore,
  });

  final Set<String> completed;
  final List<Course> courses;
  final List<Course> recommendedCourses;
  final List<Course> trendingCourses;
  final List<Course> recentCourses;
  final List<Map<String, dynamic>> enrollments;
  final Map<String, Object?> profile;
  final Future<void> Function(String, String) onComplete;
  final Future<void> Function(String)? onEnroll;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final displayName =
        (profile['display_name'] ?? profile['name'])?.toString().trim();
    final greetingName =
        displayName == null || displayName.isEmpty ? 'learner' : displayName;
    final enrolledIds =
        enrollments
            .map((item) => item['course_id']?.toString())
            .whereType<String>()
            .toSet();
    final featured =
        courses.where((course) => enrolledIds.contains(course.id)).firstOrNull;
    final enrollment = featured == null
        ? null
        : enrollments.firstWhere(
            (item) => item['course_id']?.toString() == featured.id,
            orElse: () => <String, dynamic>{},
          );
    final nextLesson = featured?.lessons.firstOrNull;
    final availableNextLesson =
        featured?.lessons.where(
            (lesson) => lesson.id == enrollment?['current_lesson_id']?.toString(),
          ).firstOrNull ??
        featured?.lessons
            .where((lesson) => !completed.contains(lesson.id))
            .firstOrNull ??
        nextLesson;
    final doneCount =
        (enrollment?['completed_lessons'] as num?)?.toInt() ??
        (featured?.lessons ?? const <Lesson>[])
            .where((lesson) => completed.contains(lesson.id))
            .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFECE8FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: AppTheme.brand,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Padhai',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.6,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
              tooltip: 'Notifications',
            ),
          ],
        ),
        const SizedBox(height: 25),
        Text(
          'Welcome, $greetingName 👋',
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'A little progress adds up. What will you learn today?',
          style: TextStyle(color: Colors.grey.shade700, height: 1.4),
        ),
        const SizedBox(height: 16),
        TextField(
          readOnly: true,
          onTap: onExplore,
          decoration: const InputDecoration(
            hintText: 'What do you want to learn today?',
            prefixIcon: Icon(Icons.search_rounded),
            suffixIcon: Icon(Icons.tune_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 16),
        _CareerBanner(onTap: onExplore),
        const SizedBox(height: 22),
        if (featured != null && availableNextLesson != null)
          _ContinueCard(
            course: featured,
            doneCount: doneCount,
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => LessonPlayerScreen(
                          course: featured,
                          lesson: availableNextLesson,
                          onComplete: onComplete,
                        ),
                  ),
                ),
          ),
        const SizedBox(height: 25),
        SectionHeading(
          'Explore categories',
          action: 'See all',
          onTap: onExplore,
        ),
        const SizedBox(height: 11),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _CategoryChip(
              label: 'AI & Machine Learning',
              icon: Icons.auto_awesome_rounded,
            ),
            _CategoryChip(label: 'Software', icon: Icons.code_rounded),
            _CategoryChip(label: 'Cloud', icon: Icons.cloud_outlined),
            _CategoryChip(label: 'Data', icon: Icons.insights_rounded),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeading('Popular categories & trending skills'),
        const SizedBox(height: 11),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _CategoryChip(
              label: 'Generative AI',
              icon: Icons.auto_awesome_rounded,
            ),
            _CategoryChip(
              label: 'Flutter & Mobile',
              icon: Icons.phone_android_rounded,
            ),
            _CategoryChip(
              label: 'Cloud Architecture',
              icon: Icons.cloud_outlined,
            ),
            _CategoryChip(
              label: 'Data Analytics',
              icon: Icons.insights_rounded,
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeading(
          'Career learning paths',
          action: 'Roadmaps',
          onTap: onExplore,
        ),
        const SizedBox(height: 11),
        const _PathCard(
          title: 'AI Product Engineer',
          subtitle: '6 courses • 20 hours • 2 of 6 completed',
          icon: Icons.psychology_rounded,
        ),
        const SizedBox(height: 24),
        SectionHeading(
          'Recommended courses',
          action: 'View all',
          onTap: onExplore,
        ),
        const SizedBox(height: 11),
        _courseCarousel(context, recommendedCourses),
        const SizedBox(height: 12),
        const SectionHeading('Trending courses', action: 'View all'),
        const SizedBox(height: 11),
        _courseCarousel(context, trendingCourses),
        const SizedBox(height: 12),
        const SectionHeading('Recently added', action: 'View all'),
        const SizedBox(height: 11),
        _courseCarousel(context, recentCourses),
      ],
    );
  }

  Widget _courseCarousel(BuildContext context, List<Course> items) => SizedBox(
    height: 315,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder:
          (_, index) => CourseHorizontalCard(
            course: items[index],
            onTap: () => _openCourse(context, items[index]),
          ),
    ),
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
            onEnroll: onEnroll,
          ),
    ),
  );
}

class _CareerBanner extends StatelessWidget {
  const _CareerBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.deepBrand,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AI CAREER PATH',
          style: TextStyle(
            color: Color(0xFFD8CFFF),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Build skills for your\nnext career move.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            height: 1.1,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Curated courses to help you grow with confidence.',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.deepBrand,
          ),
          child: const Text('Explore path →'),
        ),
      ],
    ),
  );
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFECE8FF),
        foregroundColor: AppTheme.brand,
        child: Icon(icon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right_rounded),
    ),
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.course,
    required this.doneCount,
    required this.onTap,
  });
  final Course course;
  final int doneCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4B36C8), Color(0xFF8669F3)],
      ),
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: AppTheme.brand.withValues(alpha: .2),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'PICK UP WHERE YOU LEFT OFF',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.play_lesson_rounded, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          course.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '$doneCount of ${course.lessons.length} lessons completed',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 15),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: doneCount / course.lessons.length,
            minHeight: 5,
            backgroundColor: Colors.white24,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 17),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.brand,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: onTap,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text(
            'Continue learning',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: Icon(icon, size: 16, color: AppTheme.brand),
    label: Text(
      label,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    backgroundColor: Colors.white,
    side: BorderSide.none,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    onPressed: () {},
  );
}
