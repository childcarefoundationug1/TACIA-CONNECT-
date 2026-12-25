import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../about/about_screen.dart';
import '../admin/admin_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenProfile});

  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final user = AppServices.auth.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in to continue.')));
    return Scaffold(
      appBar: AppBar(
        title: const Text('TACIA CONNECT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .4)),
        actions: [
          FutureBuilder<bool>(
            future: AppServices.isAdministrator(),
            builder: (context, snapshot) => snapshot.data == true
                ? IconButton(tooltip: 'Administration', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminScreen())), icon: const Icon(Icons.admin_panel_settings_outlined))
                : const SizedBox.shrink(),
          ),
          IconButton(tooltip: 'About TACIA', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())), icon: const Icon(Icons.info_outline)),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: AppServices.users.doc(user.uid).snapshots(),
        builder: (context, profile) {
          final rawName = profile.data?.data()?['displayName'];
          final displayName = rawName is String ? rawName.trim() : '';
          final firstName = displayName.isEmpty ? '' : displayName.split(RegExp(r'\s+')).first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(23),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Brand.deepPurple, Brand.purple, Color(0xFF6335A0)]), borderRadius: BorderRadius.circular(22)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('THE AFRICAN WAVE FOR TALENT EXPO', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)),
                    const SizedBox(height: 17),
                    Text(firstName.isEmpty ? 'Your talent.\nYour stage.\nYour Africa.' : 'Welcome, $firstName.', style: const TextStyle(color: Colors.white, fontSize: 29, height: 1.12, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 11),
                    const Text('A platform to identify, nurture, promote and develop talent across Africa and beyond.', style: TextStyle(color: Colors.white, height: 1.5, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: Brand.border)),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Share your talent', style: TextStyle(color: Brand.deepPurple, fontSize: 17, fontWeight: FontWeight.w900)),
                          SizedBox(height: 5),
                          Text('Build your member profile and let the TACIA community discover what you do.', style: TextStyle(color: Brand.muted, fontSize: 12, height: 1.45)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(onPressed: onOpenProfile, child: const Text('Get started')),
                  ],
                ),
              ),
              const SizedBox(height: 23),
              const Text('Explore the platform', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Brand.deepPurple)),
              const SizedBox(height: 12),
              const _FeatureRow(icon: Icons.people_alt_outlined, title: 'Talent discovery', detail: 'Find emerging talent and explore different disciplines.'),
              const _FeatureRow(icon: Icons.event_available_outlined, title: 'Programmes and events', detail: 'Explore expos, competitions, workshops and activities.'),
              const _FeatureRow(icon: Icons.workspace_premium_outlined, title: 'Opportunities', detail: 'Find mentorship, training and growth pathways.'),
              const _FeatureRow(icon: Icons.forum_outlined, title: 'Community', detail: 'Share achievements and engage with the TACIA network.'),
              const SizedBox(height: 12),
              const _SectionTitle('Upcoming programmes'),
              const SizedBox(height: 8),
              const _UpcomingEvents(),
              const SizedBox(height: 18),
              const _SectionTitle('Opportunities to grow'),
              const SizedBox(height: 8),
              const _OpportunityHighlights(),
              const SizedBox(height: 22),
              const Text('Our purpose', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Brand.deepPurple)),
              const SizedBox(height: 8),
              const Text('To serve a God-given purpose using talents. TACIA works with young people, professionals, schools, institutions and communities to create space for talent to flourish.', style: TextStyle(color: Brand.muted, height: 1.6)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Learn more about TACIA'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Brand.deepPurple));
}

class _UpcomingEvents extends StatelessWidget {
  const _UpcomingEvents();

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: AppServices.events.where('status', isEqualTo: 'published').orderBy('startAt').limit(3).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const _HomeEmptyNote('Programmes are temporarily unavailable.');
          if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const _HomeEmptyNote('New TACIA events and programmes will appear here.');
          return Column(
            children: snapshot.data!.docs.map((document) {
              final data = document.data();
              final date = data['startAt'];
              final dateLabel = date is Timestamp ? '${date.toDate().day}/${date.toDate().month}/${date.toDate().year}' : 'Date to be announced';
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.border)),
                child: Row(
                  children: [
                    const Icon(Icons.event_available_outlined, color: Brand.purple),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_safeText(data['title'], 'TACIA programme'), style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(dateLabel, style: const TextStyle(color: Brand.muted, fontSize: 11))])),
                  ],
                ),
              );
            }).toList(),
          );
        },
      );
}

class _OpportunityHighlights extends StatelessWidget {
  const _OpportunityHighlights();

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: AppServices.opportunities.where('status', isEqualTo: 'published').limit(3).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const _HomeEmptyNote('Opportunities are temporarily unavailable.');
          if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const _HomeEmptyNote('Mentorship, training and collaboration opportunities will appear here.');
          return Column(
            children: snapshot.data!.docs.map((document) {
              final data = document.data();
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.border)),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_outlined, color: Brand.purple),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_safeText(data['title'], 'Opportunity'), style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(_safeText(data['category'], 'TACIA opportunity'), style: const TextStyle(color: Brand.muted, fontSize: 11))])),
                  ],
                ),
              );
            }).toList(),
          );
        },
      );
}

class _HomeEmptyNote extends StatelessWidget {
  const _HomeEmptyNote(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.border)),
        child: Text(message, style: const TextStyle(color: Brand.muted, fontSize: 12, height: 1.4)),
      );
}

String _safeText(dynamic value, String fallback) => value is String && value.trim().isNotEmpty ? value.trim() : fallback;

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Brand.border)),
          child: Row(
            children: [
              Icon(icon, color: Brand.purple, size: 25),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(detail, style: const TextStyle(color: Brand.muted, fontSize: 12))])),
            ],
          ),
        ),
      );
}
