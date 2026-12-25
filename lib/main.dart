import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/brand.dart';
import 'features/auth/auth_gate.dart';
import 'features/home/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var ready = false;
  try {
    await Firebase.initializeApp();
    ready = true;
  } catch (e) {
    debugPrint('Firebase initialization pending: $e');
  }
  runApp(TaciaConnectApp(firebaseReady: ready));
}

class TaciaConnectApp extends StatelessWidget {
  const TaciaConnectApp({super.key, required this.firebaseReady});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TACIA CONNECT',
    debugShowCheckedModeBanner: false,
    theme: Brand.theme(),
    home: firebaseReady ? const SplashScreen(next: AuthGate()) : const SetupRequiredScreen(),
  );
}

class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF120D1B),
              border: Border.all(color: Brand.purpleBright, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/brand/tacia_official_logo.jpg',
                width: 146,
                height: 146,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.public,
                  size: 72,
                  color: Brand.purple,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('TACIA CONNECT', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Brand.deepPurple)),
          const SizedBox(height: 10),
          const Text('Firebase configuration is required before account, talent, event and community services can start. Add the Android Firebase configuration and deploy the included security rules.', textAlign: TextAlign.center, style: TextStyle(color: Brand.muted, height: 1.5)),
        ]),
      ),
    ),
  );
}
