import 'package:flutter/material.dart';

import '../models/course.dart';

const sampleVideo = 'YE7VzlLtp-4';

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
      Lesson('ai-2', 'Understanding the video player', 'M7lc1UVf-VE', '8 min'),
      Lesson('ai-3', 'Your learning checklist', 'aqz-KE-bpKQ', '6 min'),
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
      Lesson('java-1', 'Microservices introduction', 'M7lc1UVf-VE', '12 min'),
      Lesson('java-2', 'Service boundaries', 'aqz-KE-bpKQ', '15 min'),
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
      Lesson('aws-2', 'Building blocks of AWS', 'M7lc1UVf-VE', '14 min'),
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
      Lesson('py-1', 'Python learning starter', 'aqz-KE-bpKQ', '9 min'),
      Lesson('py-2', 'Working with data', 'M7lc1UVf-VE', '13 min'),
    ],
  ),
];
