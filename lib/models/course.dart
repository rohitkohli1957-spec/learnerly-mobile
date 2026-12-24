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
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String level;
  final Color color;
  final List<Lesson> lessons;
  final String attribution;
}
