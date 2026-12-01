import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'landing_screen.dart';

/// Decides what to show: landing page (logged out) or dashboard (logged in).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService();
  late final Stream<User?> _authStream =
      FirebaseAuth.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (authSnap.data == null) {
          return const LandingScreen();
        }

        return StreamBuilder<AppUser?>(
          stream: _auth.appUserStream(),
          builder: (context, userSnap) {
            if (userSnap.data == null) {
              return _ProfileLoading(onLogout: () => _auth.logout());
            }
            return const HomeScreen();
          },
        );
      },
    );
  }
}

class _ProfileLoading extends StatelessWidget {
  final VoidCallback onLogout;
  const _ProfileLoading({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              const Text('Setting up your account...',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              const Text(
                'If this takes more than a few seconds, your profile may be '
                'missing. Log out and register again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onLogout, child: const Text('Log out')),
            ],
          ),
        ),
      ),
    );
  }
}