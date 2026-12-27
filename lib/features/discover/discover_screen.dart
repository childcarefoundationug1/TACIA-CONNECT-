import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../../core/secure_storage_image.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const _exploreCategories = [
    _ExploreCategory(
      title: 'Music & Performing Arts',
      description: 'Discover voices, performers and creative expression.',
      imageAsset: 'assets/images/tacia/explore/music_performing_arts.jpg',
    ),
    _ExploreCategory(
      title: 'Leadership & Entrepreneurship',
      description: 'Build confidence, lead ideas and create opportunities.',
      imageAsset: 'assets/images/tacia/explore/leadership_entrepreneurship.jpg',
    ),
    _ExploreCategory(
      title: 'Education & Intellectual Development',
      description: 'Learn, exchange ideas and develop your knowledge.',
      imageAsset: 'assets/images/tacia/explore/education_intellectual.jpg',
    ),
    _ExploreCategory(
      title: 'Community Development',
      description: 'Connect with people and make a positive difference.',
      imageAsset: 'assets/images/tacia/explore/community_development.jpg',
    ),
    _ExploreCategory(
      title: 'Mentorship & Guidance',
      description: 'Learn from others and grow through meaningful guidance.',
      imageAsset: 'assets/images/tacia/explore/mentorship_guidance.jpg',
    ),
    _ExploreCategory(
      title: 'Talent & Achievement',
      description: 'Recognise potential, celebrate progress and achievement.',
      imageAsset: 'assets/images/tacia/explore/talent_achievement.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore talents',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 14, bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _exploreCategories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: double.infinity,
                          height: 225,
                          decoration: BoxDecoration(
                            color: Brand.surface,
                            border: Border.all(color: Brand.border),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Image.asset(
                            category.imageAsset,
                            width: double.infinity,
                            height: 225,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const ColoredBox(
                              color: Brand.surface,
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Brand.muted,
                                  size: 34,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category.title,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        category.description,
                        style: const TextStyle(
                          color: Brand.muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: Brand.glassDecoration(radius: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.explore_outlined,
                    color: Brand.purpleBright,
                    size: 27,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'EXPLORE INSPIRATION',
                    style: TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'KEEP EXPLORING. KEEP DISCOVERING. KEEP GROWING.',
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.3,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Every journey begins with curiosity. Discover your '
                    'strengths, embrace your interests and let your talents '
                    'open doors to new possibilities.',
                    style: TextStyle(
                      color: Brand.muted,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _ExploreCategory {
  const _ExploreCategory({
    required this.title,
    required this.description,
    required this.imageAsset,
  });

  final String title;
  final String description;
  final String imageAsset;
}

class TalentDetailsScreen extends StatelessWidget {
  const TalentDetailsScreen({
    super.key,
    required this.talentId,
    required this.talent,
  });

  final String talentId;
  final Map<String, dynamic> talent;

  @override
  Widget build(BuildContext context) {
    final name = _text(talent['displayName']).trim().isEmpty
        ? 'TACIA member'
        : _text(talent['displayName']).trim();
    final headline = _text(talent['headline']).trim();
    final bio = _text(talent['bio']).trim();
    final location = _text(talent['location']).trim();
    final photoPath = talent['photoPath'];
    final categories = _stringList(talent['categories']);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Talent profile',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: AppServices.talents.doc(talentId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _ExploreMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Profile unavailable',
              message: 'This talent profile could not be loaded.',
            );
          }

          if (snapshot.hasData) {
            final current = snapshot.data!.data();
            if (current == null || current['status'] != 'published') {
              return const _ExploreMessage(
                icon: Icons.person_off_outlined,
                title: 'Profile no longer available',
                message: 'This talent profile is not currently published.',
              );
            }

            return _TalentProfileContent(
              name: _text(current['displayName']).trim().isEmpty
                  ? name
                  : _text(current['displayName']).trim(),
              headline: _text(current['headline']).trim(),
              bio: _text(current['bio']).trim(),
              location: _text(current['location']).trim(),
              photoPath: current['photoPath'] is String
                  ? current['photoPath'] as String
                  : null,
              categories: _stringList(current['categories']),
            );
          }

          return _TalentProfileContent(
            name: name,
            headline: headline,
            bio: bio,
            location: location,
            photoPath: photoPath is String ? photoPath : null,
            categories: categories,
          );
        },
      ),
    );
  }
}

class _TalentProfileContent extends StatelessWidget {
  const _TalentProfileContent({
    required this.name,
    required this.headline,
    required this.bio,
    required this.location,
    required this.photoPath,
    required this.categories,
  });

  final String name;
  final String headline;
  final String bio;
  final String location;
  final String? photoPath;
  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 22),
          decoration: Brand.glassDecoration(
            radius: 21,
            prominent: true,
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 51,
                backgroundColor: Brand.surfaceRaised,
                child: ClipOval(
                  child: photoPath != null && photoPath!.isNotEmpty
                      ? SecureStorageImage(
                          path: photoPath,
                          width: 102,
                          height: 102,
                          placeholder: _AvatarFallback(
                            name: name,
                            size: 34,
                          ),
                        )
                      : _AvatarFallback(name: name, size: 34),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (headline.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  headline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (location.isNotEmpty) ...[
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: Brand.muted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        location,
                        style: const TextStyle(
                          color: Brand.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 21),
        if (categories.isNotEmpty) ...[
          const _SectionHeading('Talent and skills'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map((category) => _SkillTag(label: category, large: true))
                .toList(),
          ),
          const SizedBox(height: 23),
        ],
        const _SectionHeading('About this talent'),
        const SizedBox(height: 9),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: Brand.glassDecoration(radius: 16),
          child: Text(
            bio.isEmpty
                ? 'This member has not added a talent biography yet.'
                : bio,
            style: const TextStyle(
              color: Brand.muted,
              fontSize: 13,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Part of the TACIA talent community.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Brand.muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _SkillTag extends StatelessWidget {
  const _SkillTag({
    required this.label,
    this.large = false,
  });

  final String label;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 9,
        vertical: large ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: Brand.deepPurple,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Brand.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Brand.ink,
          fontSize: large ? 11 : 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({
    required this.name,
    this.size = 20,
  });

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty
        ? 'T'
        : name.trim().substring(0, 1).toUpperCase();

    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Brand.purpleBright,
          fontSize: size,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ExploreMessage extends StatelessWidget {
  const _ExploreMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 35, color: Brand.purpleBright),
            const SizedBox(height: 13),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _matchesCategory(String value, String selected) {
  final a = value.toLowerCase().trim();
  final b = selected.toLowerCase().trim();

  if (a == b) return true;

  const aliases = <String, List<String>>{
    'creative arts': [
      'music', 'dance', 'writing', 'drama', 'comedy', 'art',
      'performing arts', 'fashion', 'design',
    ],
    'leadership & entrepreneurship': [
      'leadership', 'entrepreneurship', 'entrepreneur', 'business',
      'public speaking', 'management',
    ],
    'technology & innovation': [
      'science', 'science & innovation', 'technology', 'innovation',
      'coding', 'programming', 'digital', 'ict',
      'scientific exhibitions',
    ],
    'sports & athletics': [
      'sports', 'football', 'basketball', 'volleyball',
      'athletics', 'chess', 'running',
    ],
    'education & intellectual development': [
      'education', 'intellectual development', 'learning',
      'debate', 'essay writing', 'research', 'academic',
      'public speaking',
    ],
    'media & communication': [
      'media', 'communication', 'journalism', 'photography',
      'videography', 'broadcasting', 'content creation',
    ],
    'mentorship & guidance': [
      'mentorship', 'mentorship & guidance', 'guidance',
      'coaching', 'mentoring',
    ],
    'community development': [
      'community', 'volunteering', 'social impact',
    ],
    'talent & achievement': [
      'talent', 'achievement', 'performance',
      'talent development', 'creative development',
    ],
    'capacity building': [
      'training', 'workshops', 'seminars',
    ],
    'intellectual development': [
      'public speaking', 'debate', 'essay writing', 'leadership',
    ],
    'sports': ['football', 'basketball', 'volleyball', 'athletics', 'chess'],
    'science & innovation': [
      'science', 'technology', 'innovation', 'scientific exhibitions',
    ],
    'mentorship': ['guidance', 'coaching', 'mentoring'],
    'talent development': ['talent', 'performance', 'creative development'],
  };

  return aliases[b]?.any((alias) {
        final pattern = RegExp(
          '(^|[\\s,/&|])${RegExp.escape(alias)}([\\s,/&|]|\$)',
        );
        return pattern.hasMatch(a);
      }) ?? false;
}

String _text(dynamic value) => value is String ? value : '';

List<String> _stringList(dynamic value) {
  if (value is! List) return [];
  return value
      .whereType<String>()
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}
