import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/category_badge.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void _open(BuildContext context, {required bool register}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(startAsRegister: register),
      ),
    );
  }

  Widget _section(Widget child, {Color? color, double vertical = 56}) {
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(vertical: vertical, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: child,
        ),
      ),
    );
  }

  Widget _navBar(BuildContext context) {
    return Container(
      color: Colors.white,
      child: _section(
        vertical: 14,
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.school, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                collegeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Spacer(),
            OutlinedButton(
              onPressed: () => _open(context, register: false),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Login'),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: () => _open(context, register: true),
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewCard(String title, String category, String date,
      {String department = 'All', bool urgent = false}) {
    final color = AppColors.categoryColor(category);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(AppColors.categoryIcon(category), color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    CategoryBadge.category(category),
                    CategoryBadge.department(department),
                    if (urgent) CategoryBadge.urgent(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.text)),
                const SizedBox(height: 2),
                Text(date,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF173F73), Color(0xFF2F6BD1)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: Colors.white),
              SizedBox(width: 8),
              Text('Latest Notices',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          _previewCard('Internal Examination Schedule', 'Exams', '2 Oct 2026',
              department: 'CSE', urgent: true),
          _previewCard('Full-Stack Workshop', 'Events', '10 Oct 2026',
              department: 'CSE'),
          _previewCard('Campus Placement Drive', 'Placements', '15 Oct 2026'),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900;

      final text = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CategoryBadge(
            label: 'Official digital notice board',
            color: AppColors.accent,
            icon: Icons.campaign_outlined,
          ),
          const SizedBox(height: 18),
          Text(
            'Never miss a college notice again.',
            style: TextStyle(
              fontSize: wide ? 48 : 34,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'One place for exam schedules, events, placement drives and urgent '
            'announcements, filtered for your department.',
            style: TextStyle(
                fontSize: 17, color: AppColors.textMuted, height: 1.5),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => _open(context, register: true),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Get Started: Register'),
              ),
              OutlinedButton.icon(
                onPressed: () => _open(context, register: false),
                icon: const Icon(Icons.login),
                label: const Text('Login'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      );

      return _section(
        vertical: 64,
        wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 48),
                  Expanded(child: _preview()),
                ],
              )
            : Column(children: [text, const SizedBox(height: 36), _preview()]),
      );
    });
  }

  Widget _feature(IconData icon, Color color, String title, String text) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
          const SizedBox(height: 6),
          Text(text,
              style: const TextStyle(color: AppColors.textMuted, height: 1.4)),
        ],
      ),
    );
  }

  Widget _heading(String title, String subtitle) {
    return Column(
      children: [
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.primary)),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _features() {
    return _section(
      Column(
        children: [
          _heading('Everything in one place',
              'Built for students and the staff who post notices.'),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 20,
            children: [
              _feature(
                  Icons.apartment,
                  AppColors.accent,
                  'Department-wise notices',
                  'Students see their own department plus college-wide announcements.'),
              _feature(
                  Icons.priority_high,
                  AppColors.urgent,
                  'Urgent alerts',
                  'Important notices stand out with red badges and a bell counter.'),
              _feature(
                  Icons.attach_file,
                  const Color(0xFF16A34A),
                  'Attachments',
                  'Open PDFs, images and documents attached to any notice.'),
              _feature(
                  Icons.admin_panel_settings_outlined,
                  const Color(0xFF8B5CF6),
                  'Admin and student roles',
                  'Only admins can post, edit or delete notices.'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _step(String number, String title, String text) {
    return SizedBox(
      width: 340,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary,
            child: Text(number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text)),
                const SizedBox(height: 4),
                Text(text,
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _steps() {
    return _section(
      color: Colors.white,
      Column(
        children: [
          _heading('How it works', 'Up and running in three simple steps.'),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 32,
            runSpacing: 24,
            children: [
              _step('1', 'Register',
                  'Create your account and choose your department.'),
              _step('2', 'Login', 'Sign in to open your personal dashboard.'),
              _step('3', 'Stay updated',
                  'Read notices, filter by category and download attachments.'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cta(BuildContext context) {
    return _section(
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF173F73), Color(0xFF2F6BD1)],
          ),
        ),
        child: Column(
          children: [
            const Text('Ready to get started?',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Create your account in under a minute.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => _open(context, register: true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              child: const Text('Register now'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      child: Text(
        '© ${DateTime.now().year} $collegeName. All rights reserved.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _navBar(context),
            _hero(context),
            _features(),
            _steps(),
            _cta(context),
            _footer(),
          ],
        ),
      ),
    );
  }
}