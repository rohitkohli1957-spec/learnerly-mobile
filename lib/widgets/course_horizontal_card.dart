import 'package:flutter/material.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';

class CourseHorizontalCard extends StatelessWidget {
  const CourseHorizontalCard({super.key, required this.course, required this.onTap});
  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 250,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 112, width: double.infinity, color: course.color.withValues(alpha: .16), child: Icon(Icons.school_rounded, size: 48, color: course.color)),
        Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(course.level, style: TextStyle(color: course.color, fontSize: 11, fontWeight: FontWeight.w800))), const Icon(Icons.star_rounded, size: 16, color: Colors.orange), const Text(' 4.8', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))]),
          const SizedBox(height: 7), Text(course.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5), Text('${course.lessons.length * 10} min • Learnerly Instructor', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12), SizedBox(width: double.infinity, child: FilledButton(onPressed: onTap, style: FilledButton.styleFrom(backgroundColor: AppTheme.deepBrand), child: const Text('View course'))),
        ])),
      ])),
    ),
  );
}
