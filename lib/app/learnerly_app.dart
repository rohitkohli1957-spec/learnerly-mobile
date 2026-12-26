import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../data/course_repository.dart';
import '../data/learner_api.dart';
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
  List<Course> _recommendedCourses = [];
  List<Course> _trendingCourses = [];
  List<Course> _recentCourses = [];
  List<Map<String, dynamic>> _enrollments = [];
  Set<String> _enrolledCourseIds = {};
  Map<String, String> _enrollmentIds = {};
  late final LearnerApi _api;

  @override
  void initState() {
    super.initState();
    _api = LearnerApi(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8000',
      ),
    );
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
      _trendingCourses = await repository.loadCourses(sort: 'trending');
      _recentCourses = await repository.loadCourses(sort: 'recent');
      if (_profile != null) {
        _enrollments = await _api.enrollments();
        _enrolledCourseIds =
            _enrollments
                .map((item) => item['course_id']?.toString())
                .whereType<String>()
                .toSet();
        _enrollmentIds = {
          for (final item in _enrollments)
            if (item['course_id'] != null && item['enrollment_id'] != null)
              item['course_id'].toString(): item['enrollment_id'].toString(),
        };
        final recommendationIds = await _api.recommendations();
        _recommendedCourses =
            _courses
                .where((course) => recommendationIds.contains(course.id))
                .toList();
        await _flushProgressQueue();
      }
    } catch (error) {
      debugPrint('Could not load local progress: $error');
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _signIn(String email, String password) async {
    await _api.login(email: email, password: password);
    final user = await _api.currentUser();
    await _store.signIn(
      name: user['display_name'] as String,
      email: user['email'] as String,
    );
    _profile = await _store.signedInProfile();
    final enrollments = await _api.enrollments();
    _enrolledCourseIds =
        enrollments
            .map((item) => item['course_id']?.toString())
            .whereType<String>()
            .toSet();
    _enrollmentIds = {
      for (final item in enrollments)
        if (item['course_id'] != null && item['enrollment_id'] != null)
          item['course_id'].toString(): item['enrollment_id'].toString(),
    };
    if (mounted) setState(() {});
  }

  Future<void> _register(String name, String email, String password) async {
    await _api.register(name: name, email: email, password: password);
    final user = await _api.currentUser();
    await _store.signIn(
      name: user['display_name'] as String,
      email: user['email'] as String,
    );
    _profile = await _store.signedInProfile();
    if (mounted) setState(() {});
  }

  Future<void> _signOut() async {
    await _api.logout();
    await _store.signOut();
    if (mounted) setState(() => _profile = null);
  }

  Future<void> _updateProfile(Map<String, Object?> values) async {
    await _store.updateProfile(values);
    _profile = await _store.signedInProfile();
    if (mounted) setState(() {});
  }

  Future<void> _completeLesson(String courseId, String lessonId) async {
    await _store.markComplete(lessonId);
    final enrollmentId = _enrollmentIds[courseId];
    if (enrollmentId != null) {
      final eventId = '${DateTime.now().microsecondsSinceEpoch}-$lessonId';
      try {
        await _api.updateProgress(
          enrollmentId: enrollmentId,
          lessonId: lessonId,
          clientEventId: eventId,
          clientVersion: 1,
          positionSeconds: 0,
          percentComplete: 100,
          isComplete: true,
        );
      } catch (_) {
        await _store.queueProgress(
          clientEventId: eventId,
          enrollmentId: enrollmentId,
          lessonId: lessonId,
          clientVersion: 1,
          positionSeconds: 0,
          percentComplete: 100,
          isComplete: true,
        );
      }
    }
    _completed = await _store.completed();
    if (mounted) setState(() {});
  }

  Future<void> _flushProgressQueue() async {
    for (final item in await _store.queuedProgress()) {
      try {
        await _api.updateProgress(
          enrollmentId: item['enrollment_id']! as String,
          lessonId: item['lesson_id']! as String,
          clientEventId: item['client_event_id']! as String,
          clientVersion: item['client_version']! as int,
          positionSeconds: item['position_seconds']! as int,
          percentComplete: (item['percent_complete']! as num).toDouble(),
          isComplete: item['is_complete']! as int == 1,
        );
        await _store.removeQueuedProgress(item['client_event_id']! as String);
      } catch (_) {
        break;
      }
    }
  }

  @override
  void dispose() {
    _store.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Padhai',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home:
        _ready
            ? _profile == null
                ? LoginScreen(onSignIn: _signIn, onRegister: _register)
                : MainShell(
                  courses: _courses,
                  recommendedCourses: _recommendedCourses,
                  trendingCourses: _trendingCourses,
                  recentCourses: _recentCourses,
                  enrollments: _enrollments,
                  completed: _completed,
                  onComplete: _completeLesson,
                  profile: _profile!,
                  onSignOut: _signOut,
                  onUpdateProfile: _updateProfile,
                  onEnroll: (courseId) async => _api.enroll(courseId),
                  enrolledCourseIds: _enrolledCourseIds,
                )
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}
