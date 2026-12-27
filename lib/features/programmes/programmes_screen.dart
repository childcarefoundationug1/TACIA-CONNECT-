import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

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
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _eventsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _updatesEventsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _updatesOpportunitiesStream;

  @override
  void initState() {
    super.initState();
    _programmesStream = AppServices.programmes.snapshots();
    _eventsStream = AppServices.events
        .where('status', isEqualTo: 'published')
        .orderBy('startAt')
        .limit(60)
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
            padding: const EdgeInsets.all(20),
            decoration: Brand.glassDecoration(
              radius: 20,
              prominent: true,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA INFORMATION HUB',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 11),
                Text(
                  'Discover. Participate. Grow.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Your central place for TACIA programmes, activity schedules, meetings, events, venues and official opportunities.',
                  style: TextStyle(
                    color: Brand.muted,
                    height: 1.6,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

          const _ProgrammeSectionHeading(
            number: '01',
            title: 'TACIA Programmes',
            description:
                'Explore our programme areas, their objectives, activities and ways to participate.',
          ),
          const SizedBox(height: 13),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _programmesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const _ProgrammeInfoMessage(
                  message:
                      'Programme information is temporarily unavailable.',
                );
              }

              if (!snapshot.hasData) {
                return const _ProgrammeLoading();
              }

              final areas = _visibleProgrammes(snapshot.data!);

              if (areas.isEmpty) {
                return const _ProgrammeInfoMessage(
                  message: 'Programme information is being updated.',
                );
              }

              return Column(
                children: areas.asMap().entries.map((entry) {
                  return Padding(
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
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 25),
          const _ProgrammeSectionHeading(
            number: '02',
            title: 'Schedules',
            description:
                'Keep track of published TACIA activities, starting times and scheduled durations.',
          ),
          const SizedBox(height: 13),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _eventsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const _ProgrammeInfoMessage(
                  message: 'Activity schedules could not be loaded.',
                );
              }
              if (!snapshot.hasData) return const _ProgrammeLoading();

              final documents = snapshot.data!.docs.toList()
                ..sort((a, b) => _eventStart(a.data())
                    .compareTo(_eventStart(b.data())));

              if (documents.isEmpty) {
                return const _ProgrammeInfoMessage(
                  message: 'New activity schedules will appear here.',
                );
              }

              return Column(
                children: documents.map((document) {
                  return _ProgrammeActivityCard(
                    data: document.data(),
                    showDuration: true,
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 25),
          const _ProgrammeSectionHeading(
            number: '03',
            title: 'Meetings',
            description:
                'Find TACIA meeting dates, platforms, locations and available joining information.',
          ),
          const SizedBox(height: 13),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _eventsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const _ProgrammeInfoMessage(
                  message: 'Meeting information could not be loaded.',
                );
              }
              if (!snapshot.hasData) return const _ProgrammeLoading();

              final documents = snapshot.data!.docs.where((document) {
                return _hasMeetingDetails(document.data());
              }).toList()
                ..sort((a, b) => _eventStart(a.data())
                    .compareTo(_eventStart(b.data())));

              if (documents.isEmpty) {
                return const _ProgrammeInfoMessage(
                  message:
                      'Published TACIA meetings and their joining details will appear here.',
                );
              }

              return Column(
                children: documents.map((document) {
                  return _ProgrammeActivityCard(
                    data: document.data(),
                    meeting: true,
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 25),
          const _ProgrammeSectionHeading(
            number: '04',
            title: 'Events & Venues',
            description:
                'Discover published events, their locations, dates and attendance information.',
          ),
          const SizedBox(height: 13),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _eventsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const _ProgrammeInfoMessage(
                  message: 'Event and venue information could not be loaded.',
                );
              }
              if (!snapshot.hasData) return const _ProgrammeLoading();

              final documents = snapshot.data!.docs.toList()
                ..sort((a, b) => _eventStart(a.data())
                    .compareTo(_eventStart(b.data())));

              if (documents.isEmpty) {
                return const _ProgrammeInfoMessage(
                  message: 'New TACIA events and venues will appear here.',
                );
              }

              return Column(
                children: documents.map((document) {
                  return _ProgrammeActivityCard(
                    data: document.data(),
                    showLocation: true,
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 25),
          const _ProgrammeSectionHeading(
            number: '05',
            title: 'Latest TACIA Updates',
            description:
                'Stay informed about published TACIA activities, announcements and opportunities.',
          ),
          const SizedBox(height: 13),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _updatesEventsStream,
            builder: (context, eventSnapshot) {
              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _updatesOpportunitiesStream,
                builder: (context, opportunitySnapshot) {
                  if (eventSnapshot.hasError ||
                      opportunitySnapshot.hasError) {
                    return const _ProgrammeInfoMessage(
                      message: 'The latest updates could not be loaded.',
                    );
                  }

                  if (!eventSnapshot.hasData ||
                      !opportunitySnapshot.hasData) {
                    return const _ProgrammeLoading();
                  }

                  final updates = <_ProgrammeUpdate>[];

                  for (final document in eventSnapshot.data!.docs) {
                    updates.add(
                      _ProgrammeUpdate(
                        title: _safeText(document.data()['title'])
                                .isEmpty
                            ? 'TACIA activity'
                            : _safeText(document.data()['title']),
                        description:
                            _safeText(document.data()['description']),
                        category: 'EVENT / PROGRAMME',
                        date: _readTimestamp(
                          document.data()['createdAt'],
                        ),
                      ),
                    );
                  }

                  for (final document
                      in opportunitySnapshot.data!.docs) {
                    updates.add(
                      _ProgrammeUpdate(
                        title: _safeText(document.data()['title'])
                                .isEmpty
                            ? 'TACIA opportunity'
                            : _safeText(document.data()['title']),
                        description:
                            _safeText(document.data()['description']),
                        category: _safeText(
                          document.data()['category'],
                        ).isEmpty
                            ? 'OPPORTUNITY'
                            : _safeText(document.data()['category'])
                                .toUpperCase(),
                        date: _readTimestamp(
                          document.data()['createdAt'],
                        ),
                      ),
                    );
                  }

                  updates.sort((a, b) {
                    final aDate = a.date ??
                        DateTime.fromMillisecondsSinceEpoch(0);
                    final bDate = b.date ??
                        DateTime.fromMillisecondsSinceEpoch(0);
                    return bDate.compareTo(aDate);
                  });

                  if (updates.isEmpty) {
                    return const _ProgrammeInfoMessage(
                      message:
                          'Official TACIA programme and opportunity updates will appear here when published.',
                    );
                  }

                  return Column(
                    children: updates.take(8).map((update) {
                      return _ProgrammeUpdateCard(update: update);
                    }).toList(),
                  );
                },
              );
            },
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
  return _safeText(data['meetingLink']).isNotEmpty ||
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
  });

  final Map<String, dynamic> data;
  final bool meeting;
  final bool showLocation;
  final bool showDuration;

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

    return Container(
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
  });

  final String title;
  final String description;
  final String category;
  final DateTime? date;
}

class _ProgrammeUpdateCard extends StatelessWidget {
  const _ProgrammeUpdateCard({required this.update});

  final _ProgrammeUpdate update;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
          decoration: Brand.glassDecoration(radius: 15),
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
