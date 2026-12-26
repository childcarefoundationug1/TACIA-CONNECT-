import 'dart:async';
import 'dart:ui' as ui;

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
          _HiddenAdminTapTarget(
            onAuthorized: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AdminScreen(),
                ),
              );
            },
          ),
          IconButton(tooltip: 'About TACIA', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())), icon: const Icon(Icons.info_outline)),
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
              const _HomeShowcase(),
              const SizedBox(height: 23),
              const _Heading(
                'Explore TACIA',
                'Discover opportunities and connect with the community.',
              ),
              const SizedBox(height: 13),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 126,
                      child: _MiniFeature(
                        icon: Icons.explore_outlined,
                        title: 'Discover Talents',
                        subtitle: 'Meet talented people',
                        onTap: onOpenExplore,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: SizedBox(
                      height: 126,
                      child: _MiniFeature(
                        icon: Icons.auto_awesome_outlined,
                        title: 'Programmes',
                        subtitle: 'Grow your abilities',
                        onTap: onOpenProgrammes,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: SizedBox(
                      height: 126,
                      child: _MiniFeature(
                        icon: Icons.groups_2_outlined,
                        title: 'Community',
                        subtitle: 'Connect and share',
                        onTap: onOpenCommunity,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Heading(
                'Be part of the movement',
                'Your contribution can help talent thrive.',
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.person_add_alt_1_outlined,
                title: 'Find your place in TACIA',
                detail: 'Apply as a participant, mentor, volunteer, partner, sponsor or TACIA Club.',
                onTap: onOpenJoin,
                accent: true,
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}


class _HomeShowcase extends StatefulWidget {
  const _HomeShowcase();

  @override
  State<_HomeShowcase> createState() => _HomeShowcaseState();
}

class _HomeShowcaseState extends State<_HomeShowcase> {
  static const List<_ShowcaseSlide> _slides = [
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/featured_activity.jpg',
      eyebrow: 'CELEBRATING AFRICAN TALENT',
      title: 'Every Talent Deserves to Shine.',
      caption:
          'Discover your abilities, express your creativity and let your talent make a difference.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/org_highlights.jpg',
      eyebrow: 'BUILDING ONE COMMUNITY',
      title: 'Together, We Grow Stronger.',
      caption:
          'Connecting people, inspiring ideas and creating opportunities for a brighter future.',
    ),
  ];

  Timer? _rotationTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _rotationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _slides.length;
      });
    });
  }

  @override
  void dispose() {
    _rotationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(19),
      child: SizedBox(
        width: double.infinity,
        height: 345,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 2600),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOutCubic,
                  ),
                  child: child,
                );
              },
              child: _ShowcaseScene(
                key: ValueKey<int>(_currentIndex),
                slide: _slides[_currentIndex],
              ),
            ),
            Positioned(
              left: 17,
              right: 17,
              top: 17,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Text(
                      'THE TACIA MOVEMENT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: List.generate(_slides.length, (index) {
                      final active = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        margin: const EdgeInsets.only(left: 5),
                        width: active ? 19 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? Brand.purpleBright
                              : Colors.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShowcaseScene extends StatefulWidget {
  const _ShowcaseScene({
    super.key,
    required this.slide,
  });

  final _ShowcaseSlide slide;

  @override
  State<_ShowcaseScene> createState() => _ShowcaseSceneState();
}

class _ShowcaseSceneState extends State<_ShowcaseScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _zoom;
  late final Animation<double> _eyebrowFade;
  late final Animation<Offset> _eyebrowMove;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleMove;
  late final Animation<double> _captionFade;
  late final Animation<Offset> _captionMove;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9800),
    );

    _zoom = Tween<double>(begin: 1.19, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _eyebrowFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.38, curve: Curves.easeOut),
    );

    _eyebrowMove = Tween<Offset>(
      begin: const Offset(0, 0.45),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.38, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.55, curve: Curves.easeOut),
    );

    _titleMove = Tween<Offset>(
      begin: const Offset(0, 0.38),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _captionFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.40, 0.72, curve: Curves.easeOut),
    );

    _captionMove = Tween<Offset>(
      begin: const Offset(0, 0.30),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: ValueKey<String>(widget.slide.asset),
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _zoom,
          builder: (context, child) {
            return Transform.scale(
              scale: _zoom.value,
              child: child,
            );
          },
          child: Image.asset(
            widget.slide.asset,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Container(
                color: Brand.surface,
                child: const Center(
                  child: Icon(
                    Icons.image_outlined,
                    color: Brand.muted,
                    size: 42,
                  ),
                ),
              );
            },
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.30, 1.0],
              colors: [
                Colors.black.withValues(alpha: 0.18),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.88),
              ],
            ),
          ),
        ),
        Positioned(
          left: 21,
          right: 21,
          bottom: 27,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _eyebrowFade,
                child: SlideTransition(
                  position: _eyebrowMove,
                  child: Text(
                    widget.slide.eyebrow,
                    style: const TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              FadeTransition(
                opacity: _titleFade,
                child: SlideTransition(
                  position: _titleMove,
                  child: Text(
                    widget.slide.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeTransition(
                opacity: _captionFade,
                child: SlideTransition(
                  position: _captionMove,
                  child: Text(
                    widget.slide.caption,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShowcaseSlide {
  const _ShowcaseSlide({
    required this.asset,
    required this.eyebrow,
    required this.title,
    required this.caption,
  });

  final String asset;
  final String eyebrow;
  final String title;
  final String caption;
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
    final radius = BorderRadius.circular(17);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: Brand.purple.withValues(alpha: .16),
            highlightColor: Brand.purple.withValues(alpha: .08),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF21182E).withValues(alpha: .91),
                    const Color(0xFF100D19).withValues(alpha: .94),
                    const Color(0xFF09080F).withValues(alpha: .97),
                  ],
                ),
                border: Border.all(
                  color: Brand.purpleBright.withValues(alpha: .38),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .28),
                    blurRadius: 13,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Brand.purple.withValues(alpha: .08),
                    blurRadius: 12,
                    spreadRadius: -3,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 34,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: .075),
                              Colors.white.withValues(alpha: .018),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Brand.purple.withValues(alpha: .35),
                              const Color(0xFF100D19).withValues(alpha: .85),
                            ],
                          ),
                          border: Border.all(
                            color: Brand.purpleBright.withValues(alpha: .42),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Brand.purple.withValues(alpha: .12),
                              blurRadius: 9,
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          color: const Color(0xFFD8C5F5),
                          size: 19,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFF7F2FF),
                          fontWeight: FontWeight.w900,
                          fontSize: 10.5,
                          height: 1.12,
                          letterSpacing: .35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFB7AFC3),
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 10,
                            color: Brand.purpleBright.withValues(alpha: .85),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
