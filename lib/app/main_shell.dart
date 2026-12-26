import 'package:flutter/material.dart';

import '../models/course.dart';

import '../screens/explore_screen.dart';
import '../screens/home_screen.dart';
import '../screens/my_learning_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/career_growth_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.completed,
    required this.onComplete,
    required this.courses,
    this.recommendedCourses = const [],
    this.trendingCourses = const [],
    this.recentCourses = const [],
    this.enrollments = const [],
    this.profile = const {'name': 'Guest learner', 'email': ''},
    this.onSignOut,
    this.onUpdateProfile,
    this.onEnroll,
    this.enrolledCourseIds = const {},
  });

  final Set<String> completed;
  final List<Course> courses;
  final List<Course> recommendedCourses;
  final List<Course> trendingCourses;
  final List<Course> recentCourses;
  final List<Map<String, dynamic>> enrollments;
  final Future<void> Function(String, String) onComplete;
  final Map<String, Object?> profile;
  final Future<void> Function()? onSignOut;
  final Future<void> Function(Map<String, Object?>)? onUpdateProfile;
  final Future<void> Function(String)? onEnroll;
  final Set<String> enrolledCourseIds;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        courses: widget.courses,
        recommendedCourses: widget.recommendedCourses,
        trendingCourses: widget.trendingCourses,
        recentCourses: widget.recentCourses,
        enrollments: widget.enrollments,
        profile: widget.profile,
        completed: widget.completed,
        onComplete: widget.onComplete,
        onExplore: () => setState(() => _tab = 1),
        onEnroll: widget.onEnroll,
      ),
      ExploreScreen(
        courses: widget.courses,
        completed: widget.completed,
        onComplete: widget.onComplete,
        onEnroll: widget.onEnroll,
      ),
      MyLearningScreen(
        courses: widget.courses,
        completed: widget.completed,
        onComplete: widget.onComplete,
        onEnroll: widget.onEnroll,
        enrolledCourseIds: widget.enrolledCourseIds,
      ),
      CareerGrowthScreen(onExplore: () => setState(() => _tab = 1)),
      ProfileScreen(
        profile: widget.profile,
        onSignOut: widget.onSignOut ?? () async {},
        onUpdateProfile: widget.onUpdateProfile ?? (_) async {},
      ),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'My learning',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up_rounded),
            label: 'Career',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
