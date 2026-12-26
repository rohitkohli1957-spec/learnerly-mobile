import 'package:flutter/material.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';

class EnrollmentConfirmationScreen extends StatelessWidget {
  const EnrollmentConfirmationScreen({super.key, required this.course, this.onContinue});
  final Course course;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  color: Color(0xFFECE8FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, size: 52, color: AppTheme.brand),
              ),
              const SizedBox(height: 28),
              const Text(
                'Your learning journey starts here!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, height: 1.12, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Text(
                course.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              const Text(
                'This course has been added to your learning library.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onContinue,
                  child: const Text('Continue learning'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to course'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
