import 'package:flutter/material.dart';

import '../models/course.dart';
import 'lesson_player_screen.dart';
import 'enrollment_confirmation_screen.dart';

class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({
    super.key,
    required this.course,
    required this.allCourses,
    required this.completed,
    required this.onComplete,
    this.onEnroll,
  });

  final Course course;
  final List<Course> allCourses;
  final Set<String> completed;
  final Future<void> Function(String, String) onComplete;
  final Future<void> Function(String)? onEnroll;

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  bool _saved = false;
  bool _instructorExpanded = false;
  final Set<int> _openSections = {0};

  Course get course => widget.course;

  @override
  Widget build(BuildContext context) {
    final completedCount =
        course.lessons
            .where((lesson) => widget.completed.contains(lesson.id))
            .length;
    final rating = _ratingFor(course);
    final sections = _lessonSections();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course details'),
        actions: [
          IconButton(
            tooltip: _saved ? 'Remove from list' : 'Save to list',
            onPressed: () => setState(() => _saved = !_saved),
            icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
        children: [
          _previewCard(),
          const SizedBox(height: 20),
          Text(
            course.title,
            style: const TextStyle(
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w900,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            course.subtitle,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: TextStyle(
                  color: course.color,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 6),
              _stars(rating, color: course.color, size: 18),
              const SizedBox(width: 8),
              Text(
                '(${_ratingCountFor(course)} ratings)',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Created by ${_instructorName()}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 10,
            children: [
              _meta(Icons.update_rounded, 'Updated recently'),
              _meta(Icons.language_rounded, 'English'),
              _meta(Icons.closed_caption_rounded, 'Captions'),
              _meta(Icons.signal_cellular_alt_rounded, course.level),
            ],
          ),
          const SizedBox(height: 22),
          OutlinedButton(
            onPressed: _startCourse,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(
              completedCount == 0 ? 'Start course' : 'Continue learning',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => setState(() => _saved = !_saved),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
            label: Text(_saved ? 'Saved to list' : 'Save to list'),
          ),
          const SizedBox(height: 30),
          _sectionTitle("What you'll learn"),
          const SizedBox(height: 12),
          ..._outcomes().map(
            (outcome) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(outcome, style: const TextStyle(fontSize: 15)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Curriculum'),
          const SizedBox(height: 6),
          Text(
            '${sections.length} sections · ${course.lessons.length} lectures · ${_totalDuration()}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ...sections.asMap().entries.map(
            (entry) => _curriculumSection(entry.key, entry.value),
          ),
          const SizedBox(height: 28),
          _sectionTitle('Students also bought'),
          const SizedBox(height: 12),
          ..._relatedCourses().map(_relatedCourseTile),
          const SizedBox(height: 24),
          _sectionTitle('Instructor'),
          const SizedBox(height: 14),
          _instructorCard(rating),
          const SizedBox(height: 28),
          _sectionTitle('Student feedback'),
          const SizedBox(height: 14),
          _feedbackSection(rating),
          if (course.attribution.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              course.attribution,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: _startCourse,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(
            completedCount == 0 ? 'Start course' : 'Continue learning',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }

  Widget _previewCard() => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: _startCourse,
    child: Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [course.color, course.color.withValues(alpha: .72)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 16,
            top: 10,
            child: Icon(
              Icons.auto_stories_rounded,
              size: 125,
              color: Colors.white.withValues(alpha: .13),
            ),
          ),
          const Center(
            child: Icon(
              Icons.play_circle_fill_rounded,
              color: Colors.white,
              size: 66,
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'Preview this course',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _curriculumSection(int index, List<Lesson> lessons) {
    final isOpen = _openSections.contains(index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        InkWell(
          onTap:
              () => setState(
                () =>
                    isOpen
                        ? _openSections.remove(index)
                        : _openSections.add(index),
              ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Section ${index + 1} - ${_sectionName(index)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(
                  isOpen ? Icons.remove : Icons.add,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        if (isOpen)
          ...lessons.map((lesson) {
            final lessonIndex = course.lessons.indexOf(lesson);
            final isDone = widget.completed.contains(lesson.id);
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 8, right: 2),
              leading: SizedBox(
                width: 24,
                child: Text(
                  '${lessonIndex + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              title: Text(
                lesson.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                '${isDone ? 'Completed · ' : 'Video · '}${lesson.duration}',
              ),
              trailing: Icon(
                isDone ? Icons.check_circle : Icons.play_circle_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              onTap: () => _openLesson(lesson),
            );
          }),
        const Divider(height: 1),
      ],
    );
  }

  Widget _instructorCard(double rating) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _instructorName(),
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      Text(
        _instructorRole(),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: course.color.withValues(alpha: .13),
            child: Icon(Icons.person_rounded, size: 34, color: course.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '${rating.toStringAsFixed(1)} instructor rating\n${_ratingCountFor(course)} Reviews\n${_studentsFor(course)} Students\n${_relatedCourses().length + 1} Courses',
              style: const TextStyle(height: 1.55),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        _instructorExpanded ? _instructorBio() : _shortBio(),
        maxLines: _instructorExpanded ? null : 3,
        overflow:
            _instructorExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        style: const TextStyle(height: 1.5),
      ),
      TextButton(
        onPressed:
            () => setState(() => _instructorExpanded = !_instructorExpanded),
        child: Text(_instructorExpanded ? 'Show less' : 'Show more'),
      ),
      OutlinedButton(
        onPressed: () => _showMessage('Instructor profile'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
        child: const Text('View profile'),
      ),
    ],
  );

  Widget _feedbackSection(double rating) {
    const percentages = [58, 32, 9, 1, 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 8, bottom: 7),
              child: Text('course rating'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(5, (index) {
          final stars = 5 - index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: percentages[index] / 100,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 92,
                  child: _stars(
                    stars.toDouble(),
                    color: course.color,
                    size: 15,
                  ),
                ),
                SizedBox(
                  width: 35,
                  child: Text(
                    '${percentages[index]}%',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        ..._reviews().map(
          (review) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.$1,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    _stars(5, color: course.color, size: 15),
                    const SizedBox(width: 8),
                    Text(
                      review.$2,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(review.$3),
              ],
            ),
          ),
        ),
        OutlinedButton(
          onPressed: () => _showMessage('More reviews'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('See more reviews'),
        ),
      ],
    );
  }

  Widget _relatedCourseTile(Course related) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: related.color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.auto_stories_rounded, color: related.color),
    ),
    title: Text(
      related.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
    ),
    subtitle: Text(
      '${related.category} · ${_ratingFor(related).toStringAsFixed(1)} ★',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Icon(
      Icons.chevron_right_rounded,
      color: Theme.of(context).colorScheme.primary,
    ),
    onTap:
        () => Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => CourseDetailsScreen(
                  course: related,
                  allCourses: widget.allCourses,
                  completed: widget.completed,
                  onComplete: widget.onComplete,
                ),
          ),
        ),
  );

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
  );
  Widget _meta(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 13)),
    ],
  );
  Widget _stars(double rating, {required Color color, double size = 16}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(
      5,
      (i) => Icon(
        i < rating.round() ? Icons.star_rounded : Icons.star_border_rounded,
        size: size,
        color: color,
      ),
    ),
  );

  List<List<Lesson>> _lessonSections() {
    final lessons = course.lessons;
    if (lessons.length < 2) return [lessons];
    final split = (lessons.length / 2).ceil();
    return [lessons.take(split).toList(), lessons.skip(split).toList()];
  }

  List<String> _outcomes() => [
    'Build a strong foundation in ${course.category.toLowerCase()}',
    'Understand the core concepts and terminology',
    'Apply what you learn through guided lessons',
    'Know what to study next and how to keep improving',
  ];

  List<Course> _relatedCourses() =>
      widget.allCourses.where((item) => item.id != course.id).take(3).toList();

  List<(String, String, String)> _reviews() => [
    (
      'Learner review',
      '2 months ago',
      'Clear explanations and a useful introduction.',
    ),
    (
      'Happy student',
      '3 months ago',
      'The lessons are easy to follow. Thanks!',
    ),
    (
      'Course learner',
      '4 months ago',
      'A helpful course with practical examples.',
    ),
  ];

  double _ratingFor(Course value) => 4.5;
  int _ratingCountFor(Course value) => value.lessons.length * 137 + 248;
  int _studentsFor(Course value) => value.lessons.length * 860 + 1200;
  String _instructorName() => 'Learnerly Instructor';
  String _instructorRole() => '${course.category} Educator';
  String _instructorBio() =>
      'Welcome to this course. The lessons are designed to make ${course.category.toLowerCase()} approachable with clear explanations and practical steps you can follow at your own pace.';
  String _shortBio() => _instructorBio();
  String _sectionName(int index) =>
      index == 0 ? 'Getting started' : 'Core lessons';
  String _totalDuration() => '${course.lessons.length * 10} min total length';

  Future<void> _startCourse() async {
    if (widget.onEnroll != null) {
      await widget.onEnroll!(course.id);
      if (!mounted) return;
      final nextLesson = course.lessons.cast<Lesson?>().firstWhere((lesson) => lesson != null && !widget.completed.contains(lesson.id), orElse: () => course.lessons.isEmpty ? null : course.lessons.first);
      await Navigator.push(context, MaterialPageRoute(builder: (_) => EnrollmentConfirmationScreen(course: course, onContinue: () { Navigator.pop(context); if (nextLesson != null) _openLesson(nextLesson); })));
      return;
    }
    final nextLesson = course.lessons.cast<Lesson?>().firstWhere(
      (lesson) => lesson != null && !widget.completed.contains(lesson.id),
      orElse: () => course.lessons.isEmpty ? null : course.lessons.first,
    );
    if (nextLesson != null) _openLesson(nextLesson);
  }

  void _openLesson(Lesson lesson) => Navigator.push(
    context,
    MaterialPageRoute(
      builder:
          (_) => LessonPlayerScreen(
            course: course,
            lesson: lesson,
            onComplete: widget.onComplete,
          ),
    ),
  );
  void _showMessage(String title) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$title coming soon')));
}
