import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../data/course_repository.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';
import '../screens/login_screen.dart';

class LearnerlyApp extends StatefulWidget {
  const LearnerlyApp({super.key});

  @override
  State<LearnerlyApp> createState() => _LearnerlyAppState();
}

class _LearnerlyAppState extends State<LearnerlyApp> {
  final ProgressStore _store = ProgressStore();
  Set<String> _completed = {};
  bool _ready = false;
  Map<String, Object?>? _profile;
  List<Course> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      await _store.open();
      _completed = await _store.completed();
      _profile = await _store.signedInProfile();
      final repository = CourseRepository(
        store: _store,
        baseUrl: const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://10.0.2.2:8000',
        ),
      );
      _courses = await repository.loadCourses();
    } catch (error) {
      debugPrint('Could not load local progress: $error');
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _signIn(String name, String email) async {
    await _store.signIn(name: name, email: email);
    _profile = await _store.signedInProfile();
    if (mounted) setState(() {});
  }

  Future<void> _signOut() async {
    await _store.signOut();
    if (mounted) setState(() => _profile = null);
  }

  Future<void> _updateProfile(Map<String, Object?> values) async {
    await _store.updateProfile(values);
    _profile = await _store.signedInProfile();
    if (mounted) setState(() {});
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
            ? _profile == null
                ? LoginScreen(onSignIn: _signIn)
                : MainShell(
                  courses: _courses,
                  completed: _completed,
                  onComplete: _completeLesson,
                  profile: _profile!,
                  onSignOut: _signOut,
                  onUpdateProfile: _updateProfile,
                )
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}
