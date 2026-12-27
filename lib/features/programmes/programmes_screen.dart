import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'programme_data.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../join/join_tacia_screen.dart';

class ProgrammesScreen extends StatefulWidget {
  const ProgrammesScreen({super.key});

  @override
  State<ProgrammesScreen> createState() => _ProgrammesScreenState();
}

class _ProgrammesScreenState extends State<ProgrammesScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _programmesStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _eventsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _updatesEventsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _updatesOpportunitiesStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _updatesAnnouncementsStream;

  @override
  void initState() {
    super.initState();
    _programmesStream = AppServices.programmes.snapshots();
    _eventsStream = AppServices.events
        .where('status', isEqualTo: 'published')
        .orderBy('startAt')
        .snapshots();

    _updatesEventsStream = AppServices.events
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .limit(8)
        .snapshots();

    _updatesOpportunitiesStream = AppServices.opportunities
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .limit(8)
        .snapshots();

    _updatesAnnouncementsStream = AppServices.announcements
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .limit(8)
        .snapshots();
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

  void _openCategory(BuildContext context, String category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ProgrammeCategoryScreen(
          category: category,
          programmesStream: _programmesStream,
          eventsStream: _eventsStream,
          updatesEventsStream: _updatesEventsStream,
          updatesOpportunitiesStream: _updatesOpportunitiesStream,
          updatesAnnouncementsStream: _updatesAnnouncementsStream,
          visibleProgrammes: _visibleProgrammes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TACIA Information Hub',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 250,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/tacia/programmes/programmes_hero.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: [0.0, 0.30, 0.52, 0.70, 1.0],
                        colors: [
                          Color(0xC808070D),
                          Color(0xA808070D),
                          Color(0x7008070D),
                          Color(0x2808070D),
                          Color(0x0008070D),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: 0.62,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/images/tacia/programmes/tacia_hero_logo.png',
                              width: 155,
                              height: 114,
                              fit: BoxFit.contain,
                              alignment: Alignment.centerLeft,
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'TACIA PROGRAMMES & ACTIVITIES',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Discover TACIA initiatives, follow activity schedules, access meeting information, explore events and venues, and stay informed through official updates.',
                              style: TextStyle(
                                color: Color(0xFFF0EAF7),
                                fontSize: 9,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
          const _ProgrammeSectionHeading(
            number: 'EXPLORE',
            title: 'Explore TACIA Information',
            description:
                'Everything you need to know about our programmes, activities, meetings and opportunities.',
          ),
          const SizedBox(height: 15),

          _ProgrammeCategoryCard(
            number: '01',
            title: 'TACIA Programmes',
            description:
                'Discover our programme areas, objectives, activities and opportunities to participate.',
            icon: Icons.auto_awesome_outlined,
            onTap: () => _openCategory(context, 'programmes'),
          ),
          _ProgrammeCategoryCard(
            number: '02',
            title: 'Schedules',
            description:
                'Follow upcoming and ongoing TACIA activities, dates, starting times and durations.',
            icon: Icons.calendar_month_outlined,
            onTap: () => _openCategory(context, 'schedules'),
          ),
          _ProgrammeCategoryCard(
            number: '03',
            title: 'Meetings',
            description:
                'Access meeting dates, venues, online platforms and available joining details.',
            icon: Icons.groups_outlined,
            onTap: () => _openCategory(context, 'meetings'),
          ),
          _ProgrammeCategoryCard(
            number: '04',
            title: 'Events & Venues',
            description:
                'Explore published events, their locations, dates and attendance information.',
            icon: Icons.location_on_outlined,
            onTap: () => _openCategory(context, 'events'),
          ),
          _ProgrammeCategoryCard(
            number: '05',
            title: 'TACIA Updates',
            description:
                'Stay informed about newly published activities and opportunities from TACIA.',
            icon: Icons.campaign_outlined,
            onTap: () => _openCategory(context, 'updates'),
          ),

          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: Brand.glassDecoration(radius: 17),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE AFRICAN WAVE FOR TALENT EXPO',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Every opportunity begins with participation.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Discover your strengths, take part in TACIA activities and connect with opportunities that help you grow.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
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



class _ProgrammeCategoryCard extends StatelessWidget {
  const _ProgrammeCategoryCard({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String number;
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: Brand.glassDecoration(radius: 18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF352449),
                        Color(0xFF171120),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Brand.border),
                  ),
                  child: Icon(
                    icon,
                    color: Brand.purpleBright,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SECTION $number',
                        style: const TextStyle(
                          color: Brand.purpleBright,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Brand.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Brand.muted,
                          fontSize: 10,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'VIEW ALL  →',
                        style: TextStyle(
                          color: Brand.purpleBright,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Brand.purpleBright,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgrammeCategoryScreen extends StatelessWidget {
  const _ProgrammeCategoryScreen({
    required this.category,
    required this.programmesStream,
    required this.eventsStream,
    required this.updatesEventsStream,
    required this.updatesOpportunitiesStream,
    required this.updatesAnnouncementsStream,
    required this.visibleProgrammes,
  });

  final String category;
  final Stream<QuerySnapshot<Map<String, dynamic>>> programmesStream;
  final Stream<QuerySnapshot<Map<String, dynamic>>> eventsStream;
  final Stream<QuerySnapshot<Map<String, dynamic>>> updatesEventsStream;
  final Stream<QuerySnapshot<Map<String, dynamic>>> updatesOpportunitiesStream;
  final Stream<QuerySnapshot<Map<String, dynamic>>> updatesAnnouncementsStream;
  final List<ProgrammeArea> Function(
    QuerySnapshot<Map<String, dynamic>>,
  ) visibleProgrammes;

  String get title {
    switch (category) {
      case 'programmes':
        return 'TACIA Programmes';
      case 'schedules':
        return 'Schedules';
      case 'meetings':
        return 'Meetings';
      case 'events':
        return 'Events & Venues';
      default:
        return 'TACIA Updates';
    }
  }

  String get description {
    switch (category) {
      case 'programmes':
        return 'Explore TACIA programme areas and discover how to participate.';
      case 'schedules':
        return 'Upcoming and ongoing published activities and their scheduled dates and times.';
      case 'meetings':
        return 'Meeting arrangements and available joining information.';
      case 'events':
        return 'Published events, venues and attendance information.';
      default:
        return 'Recent published TACIA activities and opportunities.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: Brand.glassDecoration(
              radius: 17,
              prominent: true,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (category == 'programmes')
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: programmesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _ProgrammeInfoMessage(
                    message: 'Programme information is unavailable.',
                  );
                }
                if (!snapshot.hasData) {
                  return const _ProgrammeLoading();
                }

                final areas = visibleProgrammes(snapshot.data!);
                if (areas.isEmpty) {
                  return const _ProgrammeInfoMessage(
                    message: 'Programme information is being updated.',
                  );
                }

                return Column(
                  children: areas.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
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
                    );
                  }).toList(),
                );
              },
            )
          else if (category == 'updates')
            _buildUpdates()
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: eventsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _ProgrammeInfoMessage(
                    message: 'Activity information could not be loaded.',
                  );
                }
                if (!snapshot.hasData) {
                  return const _ProgrammeLoading();
                }

                final now = DateTime.now();

                final documents = snapshot.data!.docs.where((document) {
                  final data = document.data();

                  if (category == 'meetings' &&
                      !_hasMeetingDetails(data)) {
                    return false;
                  }

                  if (category == 'schedules') {
                    final start = _readTimestamp(data['startAt']);
                    final end = _readTimestamp(data['endAt']);

                    if (start == null) return false;

                    return (end ?? start).isAfter(now);
                  }

                  return true;
                }).toList()
                  ..sort((a, b) => _eventStart(a.data())
                      .compareTo(_eventStart(b.data())));

                if (documents.isEmpty) {
                  return _ProgrammeInfoMessage(
                    message: category == 'meetings'
                        ? 'Published meetings will appear here when available.'
                        : category == 'schedules'
                            ? 'Upcoming activities will appear here when scheduled.'
                            : 'New published activities will appear here.',
                  );
                }

                return Column(
                  children: documents.map((document) {
                    final data = document.data();

                    return _ProgrammeActivityCard(
                      data: data,
                      meeting: category == 'meetings',
                      showLocation: category == 'events',
                      showDuration: category == 'schedules',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _ProgrammeActivityDetailScreen(
                            data: data,
                            meeting: category == 'meetings',
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildUpdates() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: updatesEventsStream,
      builder: (context, eventSnapshot) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: updatesOpportunitiesStream,
          builder: (context, opportunitySnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: updatesAnnouncementsStream,
              builder: (context, announcementSnapshot) {
                final sourceErrors = eventSnapshot.hasError ||
                    opportunitySnapshot.hasError ||
                    announcementSnapshot.hasError;

                if (eventSnapshot.hasError &&
                    opportunitySnapshot.hasError &&
                    announcementSnapshot.hasError) {
                  return const _ProgrammeInfoMessage(
                    message: 'The latest updates could not be loaded.',
                  );
                }

                if ((!eventSnapshot.hasData && !eventSnapshot.hasError) ||
                    (!opportunitySnapshot.hasData &&
                        !opportunitySnapshot.hasError) ||
                    (!announcementSnapshot.hasData &&
                        !announcementSnapshot.hasError)) {
                  return const _ProgrammeLoading();
                }

                final updates = <_ProgrammeUpdate>[];

                for (final document in eventSnapshot.data?.docs ??
                    const <QueryDocumentSnapshot<Map<String, dynamic>>>[]) {
                  final data = document.data();
                  updates.add(
                    _ProgrammeUpdate(
                      title: _safeText(data['title']).isEmpty
                          ? 'TACIA activity'
                          : _safeText(data['title']),
                      description: _safeText(data['description']),
                      category: 'EVENT / PROGRAMME',
                      date: _readTimestamp(data['createdAt']),
                      data: data,
                      isOpportunity: false,
                      isAnnouncement: false,
                    ),
                  );
                }

                for (final document in opportunitySnapshot.data?.docs ??
                    const <QueryDocumentSnapshot<Map<String, dynamic>>>[]) {
                  final data = document.data();
                  updates.add(
                    _ProgrammeUpdate(
                      title: _safeText(data['title']).isEmpty
                          ? 'TACIA opportunity'
                          : _safeText(data['title']),
                      description: _safeText(data['description']),
                      category: _safeText(data['category']).isEmpty
                          ? 'OPPORTUNITY'
                          : _safeText(data['category']).toUpperCase(),
                      date: _readTimestamp(data['createdAt']),
                      data: data,
                      isOpportunity: true,
                      isAnnouncement: false,
                    ),
                  );
                }

                for (final document in announcementSnapshot.data?.docs ??
                    const <QueryDocumentSnapshot<Map<String, dynamic>>>[]) {
                  final data = document.data();
                  updates.add(
                    _ProgrammeUpdate(
                      title: _safeText(data['title']).isEmpty
                          ? 'TACIA announcement'
                          : _safeText(data['title']),
                      description: _safeText(data['description']),
                      category: _safeText(data['category']).isEmpty
                          ? 'GENERAL NOTICE'
                          : _safeText(data['category']).toUpperCase(),
                      date: _readTimestamp(data['createdAt']),
                      data: data,
                      isOpportunity: false,
                      isAnnouncement: true,
                    ),
                  );
                }

                updates.sort((a, b) {
                  return (b.date ?? DateTime(1970))
                      .compareTo(a.date ?? DateTime(1970));
                });

                if (updates.isEmpty) {
                  return _ProgrammeInfoMessage(
                    message: sourceErrors
                        ? 'Some TACIA updates could not be loaded. Please try again later.'
                        : 'New TACIA updates will appear here when published.',
                  );
                }

                return Column(
                  children: [
                    if (sourceErrors)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _ProgrammeInfoMessage(
                          message:
                              'Some update sources are temporarily unavailable. '
                              'The available updates are shown below.',
                        ),
                      ),
                    ...updates.take(16).map((update) {
                      return _ProgrammeUpdateCard(
                        update: update,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ProgrammeUpdateDetailScreen(
                              update: update,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ProgrammeSectionHeading extends StatelessWidget {
  const _ProgrammeSectionHeading({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Brand.deepPurple,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Brand.border),
              ),
              child: Text(
                number,
                style: const TextStyle(
                  color: Brand.purpleBright,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Brand.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: const TextStyle(
            color: Brand.muted,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ProgrammeInfoMessage extends StatelessWidget {
  const _ProgrammeInfoMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: Brand.glassDecoration(radius: 14),
      child: Text(
        message,
        style: const TextStyle(
          color: Brand.muted,
          fontSize: 11,
          height: 1.5,
        ),
      ),
    );
  }
}

class _ProgrammeLoading extends StatelessWidget {
  const _ProgrammeLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 19),
      child: Center(
        child: SizedBox(
          width: 21,
          height: 21,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

DateTime _eventStart(Map<String, dynamic> data) {
  return _readTimestamp(data['startAt']) ?? DateTime(9999);
}

DateTime? _readTimestamp(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

String _safeText(dynamic value) {
  return value is String ? value.trim() : '';
}

bool _hasMeetingDetails(Map<String, dynamic> data) {
  final type = _safeText(data['type']).toLowerCase();

  return type.contains('meeting') ||
      _safeText(data['meetingLink']).isNotEmpty ||
      _safeText(data['meetingPlatform']).isNotEmpty ||
      _safeText(data['meetingId']).isNotEmpty ||
      _safeText(data['meetingPasscode']).isNotEmpty;
}

class _ProgrammeActivityCard extends StatelessWidget {
  const _ProgrammeActivityCard({
    required this.data,
    this.meeting = false,
    this.showLocation = false,
    this.showDuration = false,
    this.onTap,
  });

  final Map<String, dynamic> data;
  final bool meeting;
  final bool showLocation;
  final bool showDuration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = _safeText(data['title']).isEmpty
        ? 'TACIA activity'
        : _safeText(data['title']);
    final description = _safeText(data['description']);
    final location = _safeText(data['location']);
    final platform = _safeText(data['meetingPlatform']);
    final link = _safeText(data['meetingLink']);
    final meetingId = _safeText(data['meetingId']);
    final passcode = _safeText(data['meetingPasscode']);
    final start = _readTimestamp(data['startAt']);
    final end = _readTimestamp(data['endAt']);
    final now = DateTime.now();

    final status = start == null
        ? 'DATE TO BE ANNOUNCED'
        : (end ?? start).isBefore(now)
            ? 'COMPLETED'
            : start.isAfter(now)
                ? 'UPCOMING'
                : 'ONGOING';

    final dateText = start == null
        ? 'Date to be announced'
        : DateFormat('EEE, d MMM yyyy · HH:mm').format(start);

    final endText = end == null
        ? ''
        : DateFormat('d MMM yyyy · HH:mm').format(end);

    final duration = start != null && end != null
        ? end.difference(start)
        : null;

    final durationText = duration == null
        ? ''
        : duration.inDays >= 1
            ? '${duration.inDays} day(s)'
            : duration.inHours >= 1
                ? '${duration.inHours} hour(s)'
                : '${duration.inMinutes} minute(s)';

    final category = _safeText(data['type']).isEmpty
        ? (meeting ? 'TACIA MEETING' : 'TACIA ACTIVITY')
        : _safeText(data['type']).toUpperCase();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: Brand.glassDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meeting ? 'MEETING · $category' : category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .7,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Brand.deepPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Brand.text,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 11),
          _ProgrammeMetadataRow(
            icon: Icons.calendar_month_outlined,
            text: dateText,
          ),
          if (endText.isNotEmpty) ...[
            const SizedBox(height: 7),
            _ProgrammeMetadataRow(
              icon: Icons.event_available_outlined,
              text: 'Ends: $endText',
            ),
          ],
          if (showDuration && durationText.isNotEmpty) ...[
            const SizedBox(height: 7),
            _ProgrammeMetadataRow(
              icon: Icons.schedule_outlined,
              text: 'Duration: $durationText',
            ),
          ],
          if ((showLocation || meeting) && location.isNotEmpty) ...[
            const SizedBox(height: 7),
            _ProgrammeMetadataRow(
              icon: Icons.location_on_outlined,
              text: location,
            ),
          ],
          if (meeting) ...[
            if (platform.isNotEmpty) ...[
              const SizedBox(height: 9),
              _ProgrammeMetadataRow(
                icon: Icons.video_call_outlined,
                text: platform,
              ),
            ],
            if (link.isNotEmpty) ...[
              const SizedBox(height: 7),
              SelectableText(
                link,
                style: const TextStyle(
                  color: Brand.purpleBright,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
            if (meetingId.isNotEmpty) ...[
              const SizedBox(height: 7),
              _ProgrammeMetadataRow(
                icon: Icons.tag_outlined,
                text: 'Meeting ID: $meetingId',
              ),
            ],
            if (passcode.isNotEmpty) ...[
              const SizedBox(height: 7),
              _ProgrammeMetadataRow(
                icon: Icons.lock_outline,
                text: 'Passcode: $passcode',
              ),
            ],
          ],
        ],
      ),
      ),
    );
  }
}

class _ProgrammeActivityDetailScreen extends StatelessWidget {
  const _ProgrammeActivityDetailScreen({
    required this.data,
    required this.meeting,
  });

  final Map<String, dynamic> data;
  final bool meeting;

  @override
  Widget build(BuildContext context) {
    final title = _safeText(data['title']).isEmpty
        ? 'TACIA activity'
        : _safeText(data['title']);

    final description = _safeText(data['description']);
    final type = _safeText(data['type']);
    final location = _safeText(data['location']);
    final platform = _safeText(data['meetingPlatform']);
    final link = _safeText(data['meetingLink']);
    final meetingId = _safeText(data['meetingId']);
    final passcode = _safeText(data['meetingPasscode']);
    final start = _readTimestamp(data['startAt']);
    final end = _readTimestamp(data['endAt']);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          meeting ? 'Meeting Details' : 'Activity Details',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: Brand.glassDecoration(
              radius: 19,
              prominent: true,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meeting ? 'TACIA MEETING' : 'TACIA ACTIVITY',
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  title,
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                if (type.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Text(
                    type.toUpperCase(),
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 17),
                  const Divider(color: Brand.border),
                  const SizedBox(height: 12),
                  const Text(
                    'ABOUT THIS ACTIVITY',
                    style: TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 15),
          _activityDetailSection(
            title: 'DATE AND TIME',
            children: [
              _detailRow(
                Icons.calendar_month_outlined,
                start == null
                    ? 'Date to be announced'
                    : DateFormat('EEEE, d MMMM yyyy · HH:mm').format(start),
              ),
              if (end != null)
                _detailRow(
                  Icons.event_available_outlined,
                  'Ends: ${DateFormat('EEEE, d MMMM yyyy · HH:mm').format(end)}',
                ),
            ],
          ),
          if (location.isNotEmpty) ...[
            const SizedBox(height: 13),
            _activityDetailSection(
              title: 'VENUE AND LOCATION',
              children: [
                _detailRow(Icons.location_on_outlined, location),
              ],
            ),
          ],
          if (meeting && (
              platform.isNotEmpty ||
              link.isNotEmpty ||
              meetingId.isNotEmpty ||
              passcode.isNotEmpty
          )) ...[
            const SizedBox(height: 13),
            _activityDetailSection(
              title: 'MEETING ACCESS INFORMATION',
              children: [
                if (platform.isNotEmpty)
                  _detailRow(Icons.video_call_outlined, platform),
                if (link.isNotEmpty)
                  _detailRow(Icons.link_outlined, link),
                if (meetingId.isNotEmpty)
                  _detailRow(Icons.tag_outlined, 'Meeting ID: $meetingId'),
                if (passcode.isNotEmpty)
                  _detailRow(Icons.lock_outline, 'Passcode: $passcode'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _activityDetailSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Brand.glassDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Brand.purpleBright,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: 13),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Brand.purpleBright, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeMetadataRow extends StatelessWidget {
  const _ProgrammeMetadataRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Brand.purpleBright, size: 15),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Brand.muted,
              fontSize: 10,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgrammeUpdate {
  const _ProgrammeUpdate({
    required this.title,
    required this.description,
    required this.category,
    required this.date,
    required this.data,
    required this.isOpportunity,
    required this.isAnnouncement,
  });

  final String title;
  final String description;
  final String category;
  final DateTime? date;
  final Map<String, dynamic> data;
  final bool isOpportunity;
  final bool isAnnouncement;
}

class _ProgrammeUpdateCard extends StatelessWidget {
  const _ProgrammeUpdateCard({
    required this.update,
    required this.onTap,
  });

  final _ProgrammeUpdate update;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: Brand.glassDecoration(radius: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  update.category,
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  update.title,
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (update.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    update.description,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
                if (update.date != null) ...[
                  const SizedBox(height: 9),
                  _ProgrammeMetadataRow(
                    icon: Icons.schedule_outlined,
                    text: DateFormat('d MMM yyyy · HH:mm')
                        .format(update.date!),
                  ),
                ],
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'READ UPDATE',
                      style: TextStyle(
                        color: Brand.purpleBright,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                    SizedBox(width: 7),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Brand.purpleBright,
                      size: 15,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgrammeUpdateDetailScreen extends StatelessWidget {
  const _ProgrammeUpdateDetailScreen({required this.update});

  final _ProgrammeUpdate update;

  @override
  Widget build(BuildContext context) {
    final start = _readTimestamp(update.data['startAt']);
    final end = _readTimestamp(update.data['endAt']);
    final deadline = _readTimestamp(update.data['deadline']);
    final location = _safeText(update.data['location']);
    final type = _safeText(update.data['type']);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Update Details',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: Brand.glassDecoration(
              radius: 19,
              prominent: true,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  update.isAnnouncement
                    ? 'TACIA OFFICIAL ANNOUNCEMENT'
                    : update.isOpportunity
                        ? 'TACIA OPPORTUNITY'
                        : 'TACIA ACTIVITY UPDATE',
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  update.title,
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                if (update.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(color: Brand.border),
                  const SizedBox(height: 12),
                  const Text(
                    'ABOUT THIS UPDATE',
                    style: TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    update.description,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: Brand.glassDecoration(radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UPDATE INFORMATION',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .9,
                  ),
                ),
                const SizedBox(height: 12),
                _ProgrammeMetadataRow(
                  icon: Icons.category_outlined,
                  text: update.category,
                ),
                if (update.date != null) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.schedule_outlined,
                    text: 'Published ${DateFormat('d MMM yyyy · HH:mm').format(update.date!)}',
                  ),
                ],
                if (type.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.event_note_outlined,
                    text: type,
                  ),
                ],
                if (start != null) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.calendar_month_outlined,
                    text: 'Starts ${DateFormat('d MMM yyyy · HH:mm').format(start)}',
                  ),
                ],
                if (end != null) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.event_available_outlined,
                    text: 'Ends ${DateFormat('d MMM yyyy · HH:mm').format(end)}',
                  ),
                ],
                if (deadline != null) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.hourglass_bottom_outlined,
                    text: 'Deadline ${DateFormat('d MMM yyyy · HH:mm').format(deadline)}',
                  ),
                ],
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _ProgrammeMetadataRow(
                    icon: Icons.location_on_outlined,
                    text: location,
                  ),
                ],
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
            decoration: Brand.glassDecoration(
              radius: 20,
              prominent: true,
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
      decoration: Brand.glassDecoration(radius: 16),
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
          decoration: Brand.glassDecoration(radius: 15),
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
