import 'package:flutter/material.dart';

import '../../core/brand.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About TACIA', style: TextStyle(fontWeight: FontWeight.w900))),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: const [
            _AboutHero(),
            SizedBox(height: 22),
            _Section(title: 'Our vision', body: 'To become Africa’s leading creative and innovative talent platform.'),
            _Section(title: 'Our mission', body: 'To create a platform aiming at identifying, nurturing, promoting and developing talent(s) amongst youths across the African continent and the globe at large.'),
            _Section(title: 'Our purpose', body: 'To serve a God-given purpose using talents.'),
            _Section(title: 'Our values', body: 'Professionalism · Integrity · Teamwork · Creativity and Innovation · Commitment'),
            _Section(title: 'What we do', body: 'Talent competitions, sports tournaments, scientific exhibitions, career guidance, mentorship, psychosocial support and talent training in areas such as dance, music and writing.'),
            _Section(title: 'Capacity building', body: 'Workshops, talent talk shows, seminars, conferences, meetings and camps. TACIA also seeks collaboration with experts, professionals, schools, colleges, universities, churches and communities.'),
            SizedBox(height: 8),
            Text('TACIA INITIATIVES LIMITED', style: TextStyle(color: Brand.deepPurple, fontWeight: FontWeight.w900, letterSpacing: .5)),
            SizedBox(height: 4),
            Text('TALENTS CALLING IN AFRICA · The African Wave for Talent Expo', style: TextStyle(color: Brand.muted, height: 1.5, fontSize: 12)),
          ],
        ),
      );
}

class _AboutHero extends StatelessWidget {
  const _AboutHero();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Brand.deepPurple, Brand.purple, Color(0xFF6335A0)]), borderRadius: BorderRadius.circular(20)),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TACIA CONNECT', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
            SizedBox(height: 7),
            Text('Every talent deserves a platform.', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Text('A platform for identifying, nurturing, promoting and developing talent across Africa and beyond.', style: TextStyle(color: Colors.white70, height: 1.5)),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Brand.deepPurple, fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(color: Brand.muted, height: 1.6)),
          ],
        ),
      );
}
