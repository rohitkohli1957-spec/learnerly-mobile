import 'package:flutter/material.dart';

import 'app/learnerly_app.dart';

export 'data/course_catalogue.dart' show courses;
export 'models/course.dart' show Course, Lesson;
export 'app/learnerly_app.dart' show LearnerlyApp;

void main() => runApp(const LearnerlyApp());
