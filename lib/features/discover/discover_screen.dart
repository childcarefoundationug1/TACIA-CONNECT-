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
  final _search = TextEditingController();
  String _category = 'All';

  static const _categories = [
    'All',
    'Creative Arts',
    'Intellectual Development',
    'Sports',
    'Science & Innovation',
    'Mentorship',
    'Capacity Building',
    'Talent Development',
    'Community Development',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore talents',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF120D1B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Brand.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AFRICAN TALENT, ONE COMMUNITY',
                    style: TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.15,
                    ),
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Discover extraordinary abilities.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Explore people, skills and creative potential from across the TACIA community.',
                    style: TextStyle(
                      color: Brand.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 13),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/tacia/explore/featured_initiative.jpg',
                width: double.infinity,
                height: 112,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search name, skill or location',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text(
                  'Explore by interest',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  _category == 'All' ? 'All talents' : _category,
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 39,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: _categories.map((category) {
                final selected = _category == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = category),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Brand.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                    selectedColor: Brand.deepPurple,
                    backgroundColor: Brand.surface,
                    side: BorderSide(
                      color: selected ? Brand.purple : Brand.border,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: AppServices.talents
                  .where('status', isEqualTo: 'published')
                  .orderBy('updatedAt', descending: true)
                  .limit(60)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _ExploreMessage(
                    icon: Icons.cloud_off_outlined,
                    title: 'Talents are temporarily unavailable',
                    message: 'Please try again later.',
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final query = _search.text.trim().toLowerCase();

                final documents = snapshot.data!.docs.where((document) {
                  final data = document.data();
                  final categories = _stringList(data['categories']);

                  final matchesCategory = _category == 'All' ||
                      categories.any(
                        (value) => _matchesCategory(value, _category),
                      );

                  final haystack = [
                    _text(data['displayName']),
                    _text(data['headline']),
                    _text(data['location']),
                    _text(data['bio']),
                    ...categories,
                  ].join(' ').toLowerCase();

                  return matchesCategory && haystack.contains(query);
                }).toList();

                if (documents.isEmpty) {
                  return _ExploreMessage(
                    icon: Icons.search_off_outlined,
                    title: query.isEmpty && _category == 'All'
                        ? 'No published talents yet'
                        : 'No matching talents found',
                    message: query.isEmpty && _category == 'All'
                        ? 'Published talent profiles will appear here.'
                        : 'Try another search or choose a different category.',
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 22),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
                      child: Text(
                        '${documents.length} ${documents.length == 1 ? 'talent profile' : 'talent profiles'}',
                        style: const TextStyle(
                          color: Brand.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ...documents.map((document) {
                      final data = document.data();
                      final name = _text(data['displayName']).trim().isEmpty
                          ? 'TACIA member'
                          : _text(data['displayName']).trim();
                      final headline = _text(data['headline']).trim();
                      final location = _text(data['location']).trim();
                      final categories = _stringList(data['categories']);
                      final photoPath = data['photoPath'];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Material(
                          color: Brand.surface,
                          borderRadius: BorderRadius.circular(17),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(17),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TalentDetailsScreen(
                                    talentId: document.id,
                                    talent: data,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: Brand.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 29,
                                    backgroundColor: Brand.surfaceRaised,
                                    child: ClipOval(
                                      child: photoPath is String &&
                                              photoPath.isNotEmpty
                                          ? SecureStorageImage(
                                              path: photoPath,
                                              width: 58,
                                              height: 58,
                                              placeholder: _AvatarFallback(
                                                name: name,
                                              ),
                                            )
                                          : _AvatarFallback(name: name),
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          headline.isEmpty
                                              ? 'TACIA talent'
                                              : headline,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Brand.muted,
                                            fontSize: 11,
                                          ),
                                        ),
                                        if (location.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.location_on_outlined,
                                                size: 13,
                                                color: Brand.purpleBright,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  location,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Brand.muted,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (categories.isNotEmpty) ...[
                                          const SizedBox(height: 9),
                                          Wrap(
                                            spacing: 5,
                                            runSpacing: 5,
                                            children: categories
                                                .take(3)
                                                .map(
                                                  (category) => _SkillTag(
                                                    label: category,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 13,
                                    color: Brand.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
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
          decoration: BoxDecoration(
            color: const Color(0xFF120D1B),
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: Brand.border),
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
          decoration: BoxDecoration(
            color: Brand.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.border),
          ),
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
    'creative arts': ['music', 'dance', 'writing', 'drama', 'comedy', 'art'],
    'intellectual development': [
      'public speaking',
      'debate',
      'essay writing',
      'leadership',
    ],
    'sports': ['football', 'basketball', 'volleyball', 'athletics', 'chess'],
    'science & innovation': [
      'science',
      'technology',
      'innovation',
      'scientific exhibitions',
    ],
    'mentorship': ['guidance', 'coaching', 'mentoring'],
    'capacity building': ['training', 'workshops', 'seminars'],
    'talent development': ['talent', 'performance', 'creative development'],
    'community development': ['community', 'volunteering', 'social impact'],
  };

  return aliases[b]?.any((alias) => a == alias) ?? false;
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
