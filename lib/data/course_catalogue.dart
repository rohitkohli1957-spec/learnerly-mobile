import 'package:flutter/material.dart';

import '../models/course.dart';

const sampleVideo = 'YOJBJtIdovU';

const courses = <Course>[
  Course(
    'ai',
    'Generative AI Foundations',
    'Understand modern AI and where to use it.',
    'Artificial Intelligence',
    'Beginner',
    Color(0xFF6853E8),
    [
      Lesson(
        'ai-1',
        'Welcome to the course',
        sampleVideo,
        '10 min',
        description:
            'Sample video: Big Buck Bunny by the Blender Foundation, licensed under CC BY 3.0.',
      ),
      Lesson('ai-2', 'Understanding the video player', sampleVideo, '8 min'),
      Lesson('ai-3', 'Your learning checklist', sampleVideo, '6 min'),
    ],
    attribution:
        'Big Buck Bunny © Blender Foundation, CC BY 3.0. www.bigbuckbunny.org',
  ),
  Course(
    'java',
    'Java & Microservices',
    'Build reliable services and distributed systems.',
    'Software Development',
    'Intermediate',
    Color(0xFF147D9B),
    [
      Lesson('java-1', 'Microservices introduction', sampleVideo, '12 min'),
      Lesson('java-2', 'Service boundaries', sampleVideo, '15 min'),
    ],
  ),
  Course(
    'aws',
    'AWS Cloud Essentials',
    'Learn cloud concepts and architecture basics.',
    'Cloud & DevOps',
    'Beginner',
    Color(0xFFE58A24),
    [
      Lesson('aws-1', 'Cloud computing basics', sampleVideo, '11 min'),
      Lesson('aws-2', 'Building blocks of AWS', sampleVideo, '14 min'),
    ],
  ),
  Course(
    'python',
    'Python for Data Work',
    'Start working with data using Python.',
    'Data Science',
    'Beginner',
    Color(0xFF16866C),
    [
      Lesson('py-1', 'Python learning starter', sampleVideo, '9 min'),
      Lesson('py-2', 'Working with data', sampleVideo, '13 min'),
    ],
  ),
];
