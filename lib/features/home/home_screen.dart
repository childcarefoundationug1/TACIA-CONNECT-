import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../about/about_screen.dart';
import '../admin/admin_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenProfile, this.onOpenJoin, this.onOpenExplore, this.onOpenProgrammes, this.onOpenCommunity});

  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenJoin;
  final VoidCallback? onOpenExplore;
  final VoidCallback? onOpenProgrammes;
  final VoidCallback? onOpenCommunity;

  @override
  Widget build(BuildContext context) {
    final user = AppServices.auth.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in to continue.')));
    return Scaffold(
      appBar: AppBar(
        title: const Text('TACIA CONNECT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .45)),
        actions: [
          IconButton(tooltip: 'About TACIA', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())), icon: const Icon(Icons.info_outline)),
          _HiddenAdminTapTarget(
            onAuthorized: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AdminScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: AppServices.users.doc(user.uid).snapshots(),
        builder: (context, profile) {
          final rawName = profile.data?.data()?['displayName'];
          final name = rawName is String ? rawName.trim().split(RegExp(r'\s+')).first : '';
          return ListView(
            padding: const EdgeInsets.fromLTRB(17, 10, 17, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF120D1B),
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: Brand.border),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(
                    child: Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Brand.purpleBright,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/brand/tacia_official_logo.jpg',
                          width: 112,
                          height: 112,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.public,
                            size: 54,
                            color: Brand.purple,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('TALENTS CALLING IN AFRICA', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.15)),
                  const SizedBox(height: 17),
                  Text(name.isEmpty ? 'Welcome to TACIA.' : 'Welcome, $name.', style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.12, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text('The African Wave for Talent Expo.', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 9),
                  const Text('A community for discovering, nurturing and celebrating talent across Africa and beyond.', style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13)),
                  const SizedBox(height: 18),
                  SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Brand.deepPurple, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: onOpenJoin, icon: const Icon(Icons.diversity_3_outlined), label: const Text('JOIN TACIA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .5)))),
                ]),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Expanded(
                    child: _HomePhoto(
                      asset: 'assets/images/tacia/home/featured_activity.jpg',
                      label: 'TACIA ACTIVITIES',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HomePhoto(
                      asset: 'assets/images/tacia/home/org_highlights.jpg',
                      label: 'OUR COMMUNITY',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              const _Heading('Discover TACIA', 'Learn about our work and the people behind it.'),
              const SizedBox(height: 11),
              _ActionTile(icon: Icons.account_balance_outlined, title: 'About the organisation', detail: 'Our story, vision, mission, values and objectives.', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()))),
              const SizedBox(height: 9),
              const _Heading('What we do', 'Explore the areas where talent can grow.'),
              const SizedBox(height: 11),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                childAspectRatio: 1.52,
                children: [
                  _MiniFeature(icon: Icons.palette_outlined, title: 'Creative arts', subtitle: 'Music, dance and drama', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.psychology_outlined, title: 'Intellectual development', subtitle: 'Debate and public speaking', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.sports_basketball_outlined, title: 'Sports', subtitle: 'Games and tournaments', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.science_outlined, title: 'Science & innovation', subtitle: 'Ideas and exhibitions', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.school_outlined, title: 'Mentorship', subtitle: 'Guidance and coaching', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.groups_2_outlined, title: 'Capacity building', subtitle: 'Workshops and training', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.auto_awesome_outlined, title: 'Talent development', subtitle: 'Discover and nurture abilities', onTap: onOpenProgrammes),
                  _MiniFeature(icon: Icons.volunteer_activism_outlined, title: 'Community development', subtitle: 'People and communities', onTap: onOpenProgrammes),
                ],
              ),
              const SizedBox(height: 22),
              const _Heading('Explore the community', 'Find your next step with TACIA.'),
              const SizedBox(height: 11),
              _ActionTile(icon: Icons.explore_outlined, title: 'Explore talents', detail: 'Discover people, skills and talent profiles.', onTap: onOpenExplore),
              _ActionTile(icon: Icons.event_available_outlined, title: 'Programmes and opportunities', detail: 'View events, competitions, training and opportunities.', onTap: onOpenProgrammes),
              _ActionTile(icon: Icons.forum_outlined, title: 'Community updates', detail: 'See announcements, posts and member highlights.', onTap: onOpenCommunity),
              const SizedBox(height: 19),
              const _Heading('Upcoming activities', 'New TACIA events will appear here.'),
              const SizedBox(height: 9),
              const _UpcomingEvents(),
              const SizedBox(height: 20),
              const _Heading('Be part of the movement', 'Your contribution can help talent thrive.'),
              const SizedBox(height: 10),
              _ActionTile(icon: Icons.person_add_alt_1_outlined, title: 'Find your place in TACIA', detail: 'Apply as a participant, mentor, volunteer, partner, sponsor or TACIA Club.', onTap: onOpenJoin, accent: true),
              const SizedBox(height: 12),
              Center(child: TextButton.icon(onPressed: onOpenProfile, icon: const Icon(Icons.account_circle_outlined), label: const Text('View my profile'))),
            ],
          );
        },
      ),
    );
  }
}

class _HomePhoto extends StatelessWidget {
  const _HomePhoto({
    required this.asset,
    required this.label,
  });

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          height: 112,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Brand.surface,
                  child: const Icon(Icons.image_outlined, color: Brand.muted),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 9,
                right: 7,
                bottom: 9,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.subtitle);
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Brand.muted, fontSize: 12, height: 1.4))]);
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.detail, this.onTap, this.accent = false});
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final bool accent;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Material(color: accent ? Brand.deepPurple.withValues(alpha: .42) : Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: accent ? Brand.purple : Brand.border)), child: Row(children: [Icon(icon, color: Brand.purpleBright, size: 25), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(detail, style: const TextStyle(color: Brand.muted, fontSize: 11, height: 1.4))])), const SizedBox(width: 5), const Icon(Icons.arrow_forward_ios, size: 14, color: Brand.muted)])))));
}

class _MiniFeature extends StatelessWidget {
  const _MiniFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Brand.purpleBright, size: 23),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Brand.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingEvents extends StatelessWidget {
  const _UpcomingEvents();
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: AppServices.events.where('status', isEqualTo: 'published').orderBy('startAt').limit(3).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const _EmptyNote('Activities are temporarily unavailable.');
          if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const _EmptyNote('TACIA activities and event announcements will be displayed here.');
          return Column(children: snapshot.data!.docs.map((doc) {
            final data = doc.data();
            final rawDate = data['startAt'];
            final date = rawDate is Timestamp ? '${rawDate.toDate().day}/${rawDate.toDate().month}/${rawDate.toDate().year}' : 'Date to be announced';
            final title = data['title'] is String ? data['title'] as String : 'TACIA activity';
            return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.border)), child: Row(children: [const Icon(Icons.event_outlined, color: Brand.purpleBright), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(date, style: const TextStyle(color: Brand.muted, fontSize: 11))]))]));
          }).toList());
        },
      );
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.border)), child: Text(text, style: const TextStyle(color: Brand.muted, fontSize: 12, height: 1.45)));
}


class _HiddenAdminTapTarget extends StatefulWidget {
  const _HiddenAdminTapTarget({required this.onAuthorized});

  final VoidCallback onAuthorized;

  @override
  State<_HiddenAdminTapTarget> createState() => _HiddenAdminTapTargetState();
}

class _HiddenAdminTapTargetState extends State<_HiddenAdminTapTarget> {
  Timer? _resetTimer;
  int _tapCount = 0;
  bool _checkingAccess = false;

  void _handleTap() {
    _resetTimer?.cancel();
    _tapCount++;

    if (_tapCount < 5) {
      _resetTimer = Timer(const Duration(seconds: 2), () {
        _tapCount = 0;
      });
      return;
    }

    _tapCount = 0;

    if (_checkingAccess) return;

    _resetTimer?.cancel();
    _openAdministrator();
  }

  Future<void> _openAdministrator() async {
    _checkingAccess = true;

    try {
      final authorised = await AppServices.isAdministrator();

      if (!mounted) return;

      if (authorised) {
        widget.onAuthorized();
      }
    } catch (_) {
      // Keep the hidden entrance silent if access verification fails.
    } finally {
      _checkingAccess = false;
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: const SizedBox(
        width: 48,
        height: kToolbarHeight,
      ),
    );
  }
}
