import 'package:flutter/material.dart';

class Lesson {
  const Lesson(
    this.id,
    this.title,
    this.videoId,
    this.duration, {
    this.description = '',
  });

  final String id;
  final String title;
  final String videoId;
  final String duration;
  final String description;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    json['id'] as String,
    json['title'] as String,
    json['video_id'] as String,
    json['duration'] as String,
    description: (json['description'] as String?) ?? '',
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'video_id': videoId,
    'duration': duration,
    'description': description,
  };
}

class Course {
  const Course(
    this.id,
    this.title,
    this.subtitle,
    this.category,
    this.level,
    this.color,
    this.lessons, {
    this.attribution = '',
    this.thumbnailUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String level;
  final Color color;
  final List<Lesson> lessons;
  final String attribution;
  final String? thumbnailUrl;

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    json['id'] as String,
    json['title'] as String,
    json['subtitle'] as String,
    json['category'] as String,
    json['level'] as String,
    _courseColor(json['color'] as String?, json['category'] as String?),
    (json['lessons'] as List<dynamic>)
        .map((lesson) => Lesson.fromJson(lesson as Map<String, dynamic>))
        .toList(),
    attribution: (json['attribution'] as String?) ?? '',
    thumbnailUrl: json['thumbnail_url'] as String?,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'category': category,
    'level': level,
    'color': '#${color.toARGB32().toRadixString(16).substring(2)}',
    'lessons': lessons.map((lesson) => lesson.toJson()).toList(),
    'attribution': attribution,
    'thumbnail_url': thumbnailUrl,
  };
}

Color _courseColor(String? value, String? category) {
  if (value != null && value.isNotEmpty) {
    return Color(int.parse(value.replaceFirst('#', 'FF'), radix: 16));
  }
  switch (category?.toLowerCase()) {
    case 'ai and data science':
      return const Color(0xFF6D28D9);
    case 'flutter and mobile':
      return const Color(0xFF2563EB);
    case 'cloud architecture':
      return const Color(0xFF0F766E);
    default:
      return const Color(0xFF6D28D9);
  }
}
