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
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(17, 10, 17, 100),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(21, 24, 21, 23),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF29183D),
                      Color(0xFF171020),
                      Color(0xFF09080F),
                    ],
                    stops: [0.0, 0.48, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Brand.purpleBright.withValues(alpha: 0.48),
                    width: 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Brand.purple.withValues(alpha: 0.19),
                      blurRadius: 24,
                      spreadRadius: -5,
                      offset: const Offset(0, 9),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -24,
                      right: -18,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 112,
                        color: Brand.purpleBright.withValues(alpha: 0.055),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Brand.purpleBright.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Brand.purpleBright.withValues(alpha: 0.32),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 13,
                                color: Brand.purpleBright,
                              ),
                              SizedBox(width: 7),
                              Text(
                                '𝐘𝐎𝐔 𝐁𝐄𝐋𝐎𝐍𝐆 𝐇𝐄𝐑𝐄',
                                style: TextStyle(
                                  color: Brand.purpleBright,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 112,
                          height: 112,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFE1B9FF),
                                Color(0xFF8745C5),
                                Color(0xFF38204E),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Brand.purpleBright.withValues(alpha: 0.24),
                                blurRadius: 22,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Container(
                              color: const Color(0xFF100B17),
                              padding: const EdgeInsets.all(5),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/brand/tacia_official_logo.jpg',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.public,
                                    size: 50,
                                    color: Brand.purpleBright,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 21),
                        const Text(
                          '𝐖𝐄𝐋𝐂𝐎𝐌𝐄 𝐓𝐎 𝐓𝐀𝐂𝐈𝐀',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '𝐖𝐡𝐞𝐫𝐞 𝐲𝐨𝐮𝐫 𝐭𝐚𝐥𝐞𝐧𝐭 𝐦𝐞𝐞𝐭𝐬 𝐨𝐩𝐩𝐨𝐫𝐭𝐮𝐧𝐢𝐭𝐲, '
                          '𝐚𝐧𝐝 𝐲𝐨𝐮𝐫 𝐝𝐫𝐞𝐚𝐦𝐬 𝐟𝐢𝐧𝐝 𝐚 𝐩𝐥𝐚𝐜𝐞 𝐭𝐨 𝐠𝐫𝐨𝐰.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFE8DDF2),
                            fontSize: 15,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 17),
                        Container(
                          width: 43,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                Brand.purpleBright,
                                Colors.transparent,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '𝐘𝐨𝐮 𝐚𝐫𝐞 𝐦𝐨𝐫𝐞 𝐭𝐡𝐚𝐧 𝐚 𝐧𝐚𝐦𝐞 𝐨𝐫 𝐚 𝐟𝐚𝐜𝐞. '
                          '𝐘𝐨𝐮 𝐚𝐫𝐞 𝐚 𝐬𝐭𝐨𝐫𝐲, 𝐚 𝐠𝐢𝐟𝐭, 𝐚𝐧𝐝 𝐚 𝐰𝐨𝐫𝐥𝐝 𝐨𝐟 '
                          '𝐩𝐨𝐬𝐬𝐢𝐛𝐢𝐥𝐢𝐭𝐢𝐞𝐬 𝐰𝐚𝐢𝐭𝐢𝐧𝐠 𝐭𝐨 𝐮𝐧𝐟𝐨𝐥𝐝.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '𝐃𝐢𝐬𝐜𝐨𝐯𝐞𝐫 𝐲𝐨𝐮𝐫 𝐬𝐭𝐫𝐞𝐧𝐠𝐭𝐡𝐬. 𝐂𝐨𝐧𝐧𝐞𝐜𝐭 𝐰𝐢𝐭𝐡 𝐢𝐧𝐬𝐩𝐢𝐫𝐢𝐧𝐠 '
                          '𝐩𝐞𝐨𝐩𝐥𝐞. 𝐆𝐫𝐨𝐰 𝐛𝐞𝐲𝐨𝐧𝐝 𝐲𝐨𝐮𝐫 𝐞𝐱𝐩𝐞𝐜𝐭𝐚𝐭𝐢𝐨𝐧𝐬.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Brand.muted,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 19),
                        const Text(
                          '𝐘𝐨𝐮𝐫 𝐭𝐚𝐥𝐞𝐧𝐭 𝐦𝐚𝐭𝐭𝐞𝐫𝐬. 𝐘𝐨𝐮𝐫 𝐣𝐨𝐮𝐫𝐧𝐞𝐲 𝐢𝐬 '
                          '𝐢𝐦𝐩𝐨𝐫𝐭𝐚𝐧𝐭. 𝐘𝐨𝐮𝐫 𝐟𝐮𝐭𝐮𝐫𝐞 𝐬𝐭𝐚𝐫𝐭𝐬 𝐡𝐞𝐫𝐞.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Brand.purpleBright,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '𝐖𝐄𝐋𝐂𝐎𝐌𝐄 𝐓𝐎 𝐓𝐇𝐄 𝐓𝐀𝐂𝐈𝐀 𝐅𝐀𝐌𝐈𝐋𝐘.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _HomeShowcase(),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(21),
                decoration: Brand.glassDecoration(
                  radius: 20,
                  prominent: true,
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DISCOVER. DEVELOP. CONNECT.',
                      style: TextStyle(
                        color: Brand.purpleBright,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.35,
                      ),
                    ),
                    SizedBox(height: 13),
                    Text(
                      'Welcome to a place where creativity, passion, and potential come together. TACIA brings people, talents, and opportunities closer, creating room for individuals to discover their abilities, develop their skills, and make meaningful connections.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Great things happen when people are given the opportunity to grow. Through shared experiences, collaboration, learning, and community, we believe every individual can make a difference.',
                      style: TextStyle(
                        color: Brand.muted,
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: 17),
                    Text(
                      'Your talent matters. Your journey starts here.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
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
      title: '𝐄𝐯𝐞𝐫𝐲 𝐓𝐚𝐥𝐞𝐧𝐭 𝐃𝐞𝐬𝐞𝐫𝐯𝐞𝐬 𝐭𝐨 𝐒𝐡𝐢𝐧𝐞.',
      caption:
          'Discover your abilities, express your creativity and let your talent make a difference.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/org_highlights.jpg',
      eyebrow: 'BUILDING ONE COMMUNITY',
      title: '𝐓𝐨𝐠𝐞𝐭𝐡𝐞𝐫, 𝐖𝐞 𝐆𝐫𝐨𝐰 𝐒𝐭𝐫𝐨𝐧𝐠𝐞𝐫.',
      caption:
          'Connecting people, inspiring ideas and creating opportunities for a brighter future.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/individual_certificate.jpg',
      eyebrow: 'CELEBRATING PERSONAL ACHIEVEMENT',
      title: '𝐄𝐯𝐞𝐫𝐲 𝐀𝐜𝐡𝐢𝐞𝐯𝐞𝐦𝐞𝐧𝐭 𝐓𝐞𝐥𝐥𝐬 𝐀 𝐒𝐭𝐨𝐫𝐲.',
      caption:
          'Recognising individuals whose dedication and determination turn potential into progress.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/keynote_speaker.jpg',
      eyebrow: 'INSPIRING LEADERSHIP',
      title: '𝐈𝐝𝐞𝐚𝐬 𝐓𝐡𝐚𝐭 𝐈𝐧𝐬𝐩𝐢𝐫𝐞 𝐂𝐡𝐚𝐧𝐠𝐞.',
      caption:
          'Sharing knowledge, encouraging confidence and inspiring the next generation of African leaders.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/outdoor_discussion.jpg',
      eyebrow: 'LEARNING THROUGH CONNECTION',
      title: '𝐆𝐫𝐨𝐰𝐢𝐧𝐠 𝐓𝐨𝐠𝐞𝐭𝐡𝐞𝐫.',
      caption:
          'Meaningful conversations create room for learning, mentorship and new possibilities.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/group_certificates.jpg',
      eyebrow: 'RECOGNISING EXCELLENCE',
      title: '𝐒𝐮𝐜𝐜𝐞𝐬𝐬 𝐖𝐨𝐫𝐭𝐡 𝐂𝐞𝐥𝐞𝐛𝐫𝐚𝐭𝐢𝐧𝐠.',
      caption:
          'Every milestone represents effort, growth and the courage to keep moving forward.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/certificate_handover.jpg',
      eyebrow: 'HONOURING DEDICATION',
      title: '𝐄𝐯𝐞𝐫𝐲 𝐒𝐭𝐞𝐩 𝐃𝐞𝐬𝐞𝐫𝐯𝐞𝐬 𝐑𝐞𝐜𝐨𝐠𝐧𝐢𝐭𝐢𝐨𝐧.',
      caption:
          'Celebrating commitment and the people who make meaningful progress possible.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/outdoor_gathering.jpg',
      eyebrow: 'A MOVEMENT OF POSSIBILITIES',
      title: '𝐒𝐭𝐫𝐨𝐧𝐠𝐞𝐫 𝐓𝐡𝐫𝐨𝐮𝐠𝐡 𝐔𝐧𝐢𝐭𝐲.',
      caption:
          'Bringing people together around shared dreams, learning and community development.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/outdoor_team.jpg',
      eyebrow: 'ONE TEAM, MANY DREAMS',
      title: '𝐁𝐞𝐥𝐨𝐧𝐠𝐢𝐧𝐠 𝐂𝐫𝐞𝐚𝐭𝐞𝐬 𝐏𝐨𝐬𝐬𝐢𝐛𝐢𝐥𝐢𝐭𝐲.',
      caption:
          'A community where people connect, support one another and discover what they can achieve.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/courtyard_team.jpg',
      eyebrow: 'TOGETHER WE MAKE A DIFFERENCE',
      title: '𝐂𝐨𝐦𝐦𝐮𝐧𝐢𝐭𝐲 𝐈𝐬 𝐎𝐮𝐫 𝐒𝐭𝐫𝐞𝐧𝐠𝐭𝐡.',
      caption:
          'Shared experiences build lasting connections and create opportunities for everyone to grow.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/mentoring_circle.jpg',
      eyebrow: 'MENTORSHIP AND GUIDANCE',
      title: '𝐆𝐮𝐢𝐝𝐚𝐧𝐜𝐞 𝐎𝐩𝐞𝐧𝐬 𝐍𝐞𝐰 𝐏𝐚𝐭𝐡𝐬.',
      caption:
          'Listening, sharing experience and encouraging one another helps talent reach its potential.',
    ),
    _ShowcaseSlide(
      asset: 'assets/images/tacia/home/team_consultation.jpg',
      eyebrow: 'PLANNING A BRIGHTER FUTURE',
      title: '𝐁𝐢𝐠 𝐃𝐫𝐞𝐚𝐦𝐬 𝐁𝐞𝐠𝐢𝐧 𝐓𝐨𝐠𝐞𝐭𝐡𝐞𝐫.',
      caption:
          'Collaboration, thoughtful planning and shared purpose turn ideas into meaningful action.',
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
                      fontWeight: FontWeight.w700,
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.detail, this.onTap, this.accent = false});
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final bool accent;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: Brand.glassDecoration(
                radius: 15,
                prominent: accent,
              ),
              child: Row(
                children: [
                  Icon(icon, color: Brand.purpleBright, size: 25),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        Text(
                          detail,
                          style: const TextStyle(
                            color: Brand.muted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Brand.muted),
                ],
              ),
            ),
          ),
        ),
      );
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
