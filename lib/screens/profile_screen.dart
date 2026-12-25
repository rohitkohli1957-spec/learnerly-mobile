import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onSignOut,
    required this.onUpdateProfile,
  });
  final Map<String, Object?> profile;
  final Future<void> Function() onSignOut;
  final Future<void> Function(Map<String, Object?>) onUpdateProfile;

  String get name => (profile['name'] as String?) ?? 'Learner';
  String get email => (profile['email'] as String?) ?? '';
  String get phone => (profile['phone'] as String?) ?? '';
  String get goal => (profile['goal'] as String?) ?? '';
  String get avatar => (profile['avatar'] as String?) ?? '';

  Future<void> _edit(
    BuildContext context,
    String title,
    String field,
    String current, {
    TextInputType type = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              keyboardType: type,
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    controller.dispose();
    if (value != null) await onUpdateProfile({field: value});
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 8),
      const Text(
        'My profile',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: -.7,
        ),
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEDE8FF), Color(0xFFF9F7FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: const Color(0xFFECE8FF),
              child:
                  avatar.isEmpty
                      ? const Icon(
                        Icons.person_rounded,
                        size: 44,
                        color: AppTheme.brand,
                      )
                      : Text(avatar, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(email, style: const TextStyle(color: Colors.black54)),
            TextButton.icon(
              onPressed:
                  () => _edit(
                    context,
                    'Choose avatar initial or emoji',
                    'avatar',
                    avatar,
                  ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit avatar'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _heading('ACCOUNT'),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppTheme.brand),
              title: const Text('Primary info'),
              subtitle: Text(
                '$name\n${phone.isEmpty ? 'Add a phone number' : phone}',
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.edit_outlined),
              onTap:
                  () => _edit(
                    context,
                    'Phone number',
                    'phone',
                    phone,
                    type: TextInputType.phone,
                  ),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: const Icon(Icons.email_outlined, color: AppTheme.brand),
              title: const Text('Email'),
              subtitle: Text(email),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _heading('LEARNING PROFILE'),
      Card(
        child: ListTile(
          leading: const Icon(Icons.flag_outlined, color: AppTheme.brand),
          title: const Text('Career goal'),
          subtitle: Text(
            goal.isEmpty ? 'Add a goal to personalize your learning' : goal,
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _edit(context, 'Career goal', 'goal', goal),
        ),
      ),
      const SizedBox(height: 14),
      _heading('PURCHASE HISTORY'),
      const Card(
        child: ListTile(
          leading: Icon(Icons.receipt_long_outlined, color: AppTheme.brand),
          title: Text('No purchases yet'),
          subtitle: Text('Course purchases will appear here.'),
        ),
      ),
      const SizedBox(height: 14),
      _heading('MORE'),
      const Card(
        child: Column(
          children: [
            ListTile(
              leading: Icon(
                Icons.local_fire_department_outlined,
                color: AppTheme.brand,
              ),
              title: Text('Learning activity'),
              subtitle: Text('Track your streak and weekly study time'),
            ),
            Divider(height: 1, indent: 60),
            ListTile(
              leading: Icon(Icons.notifications_none, color: AppTheme.brand),
              title: Text('Notifications'),
              subtitle: Text('Choose reminders for your learning goals'),
            ),
            Divider(height: 1, indent: 60),
            ListTile(
              leading: Icon(Icons.help_outline, color: AppTheme.brand),
              title: Text('Help and support'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Card(
        child: ListTile(
          leading: const Icon(Icons.logout, color: Colors.redAccent),
          title: const Text(
            'Log out',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
          onTap: onSignOut,
        ),
      ),
      const SizedBox(height: 20),
    ],
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: Colors.black54,
      ),
    ),
  );
}
