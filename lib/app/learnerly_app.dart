import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class LearnerlyApp extends StatefulWidget {
  const LearnerlyApp({super.key});

  @override
  State<LearnerlyApp> createState() => _LearnerlyAppState();
}

class _LearnerlyAppState extends State<LearnerlyApp> {
  final ProgressStore _store = ProgressStore();
  Set<String> _completed = {};
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      await _store.open();
      _completed = await _store.completed();
    } catch (error) {
      debugPrint('Could not load local progress: $error');
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _completeLesson(String lessonId) async {
    await _store.markComplete(lessonId);
    _completed = await _store.completed();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Learnerly',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home:
        _ready
            ? MainShell(completed: _completed, onComplete: _completeLesson)
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}
