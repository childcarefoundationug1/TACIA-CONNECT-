import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;
  String? _message;
  bool _messageIsError = true;

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
      _messageIsError = true;
    });
    try {
      if (_register) {
        final credential = await AppServices.auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final user = credential.user;
        if (user != null) {
          final memberName = _name.text.trim();
          // A display-name update is helpful but must not make an already
          // created Firebase account look like registration itself failed.
          try {
            await user.updateDisplayName(memberName);
          } on FirebaseAuthException catch (error) {
            debugPrint('TACIA display-name update failed [${error.code}]: ${error.message}');
          }
          // The AuthGate also calls ensureProfile. Its transaction makes this
          // safe and prevents duplicate profile documents during auth changes.
          await AppServices.ensureProfile(
            AppServices.auth.currentUser ?? user,
            name: memberName,
          );
        }
      } else {
        await AppServices.auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _message = _friendlyAuthError(error));
    } on FirebaseException catch (error) {
      debugPrint('TACIA Firebase operation failed [${error.plugin}/${error.code}]: ${error.message}');
      if (mounted) {
        setState(() {
          _message = error.code == 'permission-denied'
              ? 'Your sign-in may have succeeded, but TACIA could not save your member profile. The database denied access. The TACIA administrator must verify that the Firestore security rules are deployed.'
              : error.code == 'unavailable' || error.code == 'deadline-exceeded'
                  ? 'TACIA could not reach its database. Check your internet connection and try again.'
                  : 'TACIA could not finish setting up your account (${error.code}). Please try again or contact the administrator.';
        });
      }
    } catch (error, stackTrace) {
      debugPrint('TACIA account operation failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _message = 'TACIA could not complete account setup. Please check your connection. If this continues, contact the TACIA administrator.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'An account already uses this email address. Sign in instead.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password with at least six characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email address or password is incorrect.';
      case 'operation-not-allowed':
        return 'Email and password registration is not enabled for TACIA yet. Please contact the TACIA administrator.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'A network connection is required. Check your internet and try again.';
      case 'internal-error':
        return 'Firebase Authentication returned an internal error. Please try again; if it continues, contact the TACIA administrator.';
      case 'app-not-authorized':
      case 'configuration-not-found':
        return 'This TACIA app is not fully authorized in Firebase. The administrator must verify the Android app configuration.';
      default:
        return 'Authentication could not be completed (Firebase: ${error.code}). Please try again. If it continues, share this error code with the TACIA administrator.';
    }
  }

  Future<void> _resetPassword() async {
    final address = _email.text.trim();
    if (!address.contains('@')) {
      setState(() {
        _message = 'Enter your email address first.';
        _messageIsError = true;
      });
      return;
    }
    try {
      await AppServices.auth.sendPasswordResetEmail(email: address);
      if (mounted) {
        setState(() {
          _message = 'If an account exists for that address, a password reset email has been sent.';
          _messageIsError = false;
        });
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = _friendlyAuthError(error);
          _messageIsError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 138,
                          height: 138,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF120D1B),
                            border: Border.all(color: Brand.purpleBright, width: 2),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/brand/tacia_official_logo.jpg',
                              width: 134,
                              height: 134,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.public,
                                size: 70,
                                color: Brand.purple,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text('TACIA CONNECT', textAlign: TextAlign.center, style: TextStyle(color: Brand.deepPurple, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: .5)),
                      const SizedBox(height: 5),
                      const Text('THE AFRICAN WAVE FOR TALENT EXPO', textAlign: TextAlign.center, style: TextStyle(color: Brand.muted, fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 34),
                      Text(_register ? 'Create your account' : 'Welcome back', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Brand.ink)),
                      const SizedBox(height: 7),
                      Text(_register ? 'Join a platform built to identify, nurture and promote talent.' : 'Sign in to continue to your talent community.', style: const TextStyle(color: Brand.muted, height: 1.4)),
                      const SizedBox(height: 22),
                      if (_register) ...[
                        TextFormField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
                          validator: (value) => value == null || value.trim().length < 2 || value.trim().length > 100 ? 'Enter a name between 2 and 100 characters.' : null,
                        ),
                        const SizedBox(height: 13),
                      ],
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined)),
                        validator: (value) => value == null || value.trim().length > 254 || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim()) ? 'Enter a valid email address.' : null,
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        autofillHints: _register ? const [AutofillHints.newPassword] : const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscure ? 'Show password' : 'Hide password',
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          ),
                        ),
                        validator: (value) => value == null || value.length < 6 ? 'Use at least 6 characters.' : null,
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 12),
                        Text(_message!, style: TextStyle(color: _messageIsError ? Brand.red : Colors.green.shade800, height: 1.4)),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Text(_register ? 'Create account' : 'Sign in'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _busy ? null : () => setState(() {
                          _register = !_register;
                          _message = null;
                          _messageIsError = true;
                        }),
                        child: Text(_register ? 'Already registered? Sign in' : 'New to TACIA? Create an account'),
                      ),
                      if (!_register) Align(alignment: Alignment.center, child: TextButton(onPressed: _busy ? null : _resetPassword, child: const Text('Forgot password?'))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
