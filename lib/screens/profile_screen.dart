import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 8),
      const Text(
        'Your profile',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: -.7,
        ),
      ),
      const SizedBox(height: 23),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFECE8FF),
              child: Icon(
                Icons.person_rounded,
                size: 42,
                color: AppTheme.brand,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Guest learner',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 4),
            Text(
              'Your progress is saved on this device.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      const Text(
        'PREFERENCES',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: Colors.black54,
        ),
      ),
      const SizedBox(height: 9),
      const Card(
        child: ListTile(
          leading: Icon(Icons.lock_outline_rounded, color: AppTheme.brand),
          title: Text('Account', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Sign-in can be connected when a backend is ready.'),
        ),
      ),
      const Card(
        child: ListTile(
          leading: Icon(Icons.storage_outlined, color: AppTheme.brand),
          title: Text(
            'Local storage',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('SQLite stores lesson completion locally.'),
        ),
      ),
    ],
  );
}
