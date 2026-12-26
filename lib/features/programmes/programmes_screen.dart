import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'programme_data.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../events/events_screen.dart';
import '../join/join_tacia_screen.dart';
import '../opportunities/opportunities_screen.dart';

class ProgrammesScreen extends StatefulWidget {
  const ProgrammesScreen({super.key});

  @override
  State<ProgrammesScreen> createState() => _ProgrammesScreenState();
}

class _ProgrammesScreenState extends State<ProgrammesScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _programmesStream;

  @override
  void initState() {
    super.initState();
    _programmesStream = AppServices.programmes.snapshots();
  }

  List<ProgrammeArea> _visibleProgrammes(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final documents = {
      for (final document in snapshot.docs) document.id: document.data(),
    };

    final areas = <ProgrammeArea>[];

    for (final original in programmeDefaults) {
      final data = documents.remove(original.id);

      final area = data == null
          ? original
          : ProgrammeArea.fromMap(
              original.id,
              data,
              fallback: original,
            );

      if (area.isPublished) {
        areas.add(area);
      }
    }

    areas.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return areas;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programmes',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: Brand.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA INITIATIVES',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 11),
                Text(
                  'Discover. Develop. Make an impact.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Explore programmes designed to identify, nurture, promote and develop talents.',
                  style: TextStyle(
                    color: Brand.muted,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const Text(
            'Explore opportunities',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 11),
          _ProgrammeLink(
            icon: Icons.event_available_outlined,
            title: 'Events & Competitions',
            description:
                'Discover upcoming TACIA activities, expos, sports and competitions. Register for published events.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const EventsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _ProgrammeLink(
            icon: Icons.lightbulb_outline,
            title: 'Opportunities',
            description:
                'Explore mentorship, training and development opportunities. Apply and track your response.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OpportunitiesScreen(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Our programme areas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          const Text(
            'Select any programme to explore its objectives, activities and ways to participate.',
            style: TextStyle(
              color: Brand.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _programmesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 25),
                  child: Center(
                    child: Text(
                      'Programme information is temporarily unavailable.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Brand.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 25),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final areas = _visibleProgrammes(snapshot.data!);

              if (areas.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 25),
                  child: Center(
                    child: Text(
                      'Programme information is being updated.',
                      style: TextStyle(color: Brand.muted, fontSize: 12),
                    ),
                  ),
                );
              }

              return Column(
                children: areas.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _AreaCard(
                      area: entry.value,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _ProgrammeDetailScreen(
                            area: entry.value,
                            number: entry.key + 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ).toList(),
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Brand.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The African Wave for Talent Expo.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'A platform to inspire, advocate for and nurture talent across Africa.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeDetailScreen extends StatelessWidget {
  const _ProgrammeDetailScreen({
    required this.area,
    required this.number,
  });

  final ProgrammeArea area;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programme Details',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 35),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (area.imageAsset != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      area.imageAsset!,
                      width: double.infinity,
                      height: 175,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 57,
                    height: 57,
                    decoration: BoxDecoration(
                      color: Brand.deepPurple,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      area.icon,
                      color: Brand.purpleBright,
                      size: 30,
                    ),
                  ),
                const SizedBox(height: 17),
                Text(
                  'PROGRAMME  ${number.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  area.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  area.detail,
                  style: const TextStyle(
                    color: Brand.muted,
                    height: 1.6,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          _DetailSection(
            icon: Icons.info_outline,
            title: 'About this programme',
            child: Text(
              area.overview,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.flag_outlined,
            title: 'Programme objectives',
            child: Column(
              children: area.objectives
                  .map((item) => _DetailBullet(text: item))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.auto_awesome_outlined,
            title: 'Key activities',
            child: Column(
              children: area.activities
                  .map((item) => _DetailBullet(text: item))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.people_outline,
            title: 'Who can participate?',
            child: Text(
              area.participants,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF211632),
                  Color(0xFF100D19),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BE PART OF THE MOVEMENT',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Your talent deserves a platform.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Apply to participate, mentor, volunteer, partner, sponsor or establish a TACIA Club.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const JoinTaciaScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('GET INVOLVED'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Brand.purpleBright, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _DetailBullet extends StatelessWidget {
  const _DetailBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(
              Icons.circle,
              size: 7,
              color: Brand.purpleBright,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeLink extends StatelessWidget {
  const _ProgrammeLink({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Brand.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: Brand.purpleBright, size: 27),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Brand.muted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: Brand.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({
    required this.area,
    required this.onTap,
  });

  final ProgrammeArea area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Brand.border),
          ),
          child: Row(
            children: [
              if (area.imageAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    area.imageAsset!,
                    width: 74,
                    height: 58,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: Brand.deepPurple.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    area.icon,
                    color: Brand.purpleBright,
                    size: 21,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      area.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      area.detail,
                      style: const TextStyle(
                        color: Brand.muted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Brand.purpleBright,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
