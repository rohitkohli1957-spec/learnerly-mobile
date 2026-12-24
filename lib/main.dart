// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const LearnerlyApp());
}

class LearnerlyApp extends StatelessWidget {
  const LearnerlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learnerly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3157D5)),
        useMaterial3: true,
      ),
      home: const LearningHomePage(),
    );
  }
}

class LearningHomePage extends StatefulWidget {
  const LearningHomePage({super.key});

  @override
  State<LearningHomePage> createState() => _LearningHomePageState();
}

class _LearningHomePageState extends State<LearningHomePage> {
  int _completedLessons = 0;

  void _completeLesson() {
    setState(() {
      _completedLessons += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learnerly'),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 72,
                  color: Color(0xFF3157D5),
                ),
                const SizedBox(height: 20),
                Text(
                  'Your learning journey starts here',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'A fresh Flutter foundation for Learnerly.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          '$_completedLessons',
                          key: const Key('completedLessons'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const Text('Lessons completed'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _completeLesson,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Complete a sample lesson'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
