import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../home/main_shell.dart';
import 'sign_in_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _profileUid;
  Future<void>? _profileFuture;

  Future<void> _prepareProfile(User user) {
    if (_profileUid != user.uid || _profileFuture == null) {
      _profileUid = user.uid;
      _profileFuture = AppServices.ensureProfile(user);
    }
    return _profileFuture!;
  }

  void _retryProfile() {
    setState(() {
      _profileUid = null;
      _profileFuture = null;
    });
  }

  String _profileErrorMessage(Object? error) {
    if (error is FirebaseException) {
      debugPrint('TACIA profile setup failed [${error.plugin}/${error.code}]: ${error.message}');
      if (error.code == 'permission-denied') {
        return 'Your TACIA account has been created, but the database refused to save your member profile. The TACIA administrator must check that the Firestore security rules for this project have been deployed. Once corrected, tap Retry profile setup.';
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return 'Your TACIA account has been created, but the database is not reachable. Check your internet connection, then tap Retry profile setup.';
      }
      return 'Your TACIA account has been created, but profile setup failed (${error.code}). Please retry or contact the TACIA administrator.';
    }
    debugPrint('TACIA profile setup failed: $error');
    return 'Your TACIA account has been created, but TACIA could not finish setting up your member profile. Check your connection and retry.';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AppServices.auth.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return const _AuthProblem(message: 'Authentication could not be checked. Please restart the app and try again.');
        }
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final user = authSnapshot.data;
        if (user == null) {
          _profileUid = null;
          _profileFuture = null;
          return const SignInScreen();
        }
        return FutureBuilder<void>(
          key: ValueKey(user.uid),
          future: _prepareProfile(user),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.hasError) {
              return _AuthProblem(
                message: _profileErrorMessage(profileSnapshot.error),
                actionLabel: 'Retry profile setup',
                onAction: _retryProfile,
                secondaryLabel: 'Sign out',
                onSecondary: () => AppServices.auth.signOut(),
              );
            }
            if (profileSnapshot.connectionState != ConnectionState.done) {
              return const _LoadingScreen();
            }
            return const MainShell();
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Brand.purple)),
      );
}

class _AuthProblem extends StatelessWidget {
  const _AuthProblem({
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 42, color: Brand.purple),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Brand.muted, height: 1.5)),
                if (onAction != null) ...[
                  const SizedBox(height: 18),
                  FilledButton(onPressed: onAction, child: Text(actionLabel ?? 'Continue')),
                ],
                if (onSecondary != null)
                  TextButton(onPressed: onSecondary, child: Text(secondaryLabel ?? 'Cancel')),
              ],
            ),
          ),
        ),
      );
}
