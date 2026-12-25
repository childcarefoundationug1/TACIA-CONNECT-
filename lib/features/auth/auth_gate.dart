import 'package:firebase_auth/firebase_auth.dart';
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
                message: 'Your member profile could not be prepared. Check your connection and try again.',
                actionLabel: 'Return to sign in',
                onAction: () => AppServices.auth.signOut(),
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
        body: Center(child: CircularProgressIndicator()),
      );
}

class _AuthProblem extends StatelessWidget {
  const _AuthProblem({required this.message, this.actionLabel, this.onAction});
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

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
              ],
            ),
          ),
        ),
      );
}
