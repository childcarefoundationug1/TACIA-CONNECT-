import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  Future<void> _register(String eventId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sign in again to register.')));
      return;
    }
    final registration = AppServices.events.doc(eventId).collection('registrations').doc(user.uid);
    try {
      final created = await AppServices.db.runTransaction<bool>((transaction) async {
        final existing = await transaction.get(registration);
        if (existing.exists) return false;
        transaction.set(registration, {'uid': user.uid, 'createdAt': FieldValue.serverTimestamp()});
        return true;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(created ? 'Your registration has been recorded.' : 'You are already registered for this event.')));
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        final message = error.code == 'permission-denied'
            ? 'Registration is unavailable for this event. It may have closed.'
            : 'Your registration could not be completed. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  Future<void> _withdraw(String eventId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) return;
    try {
      await AppServices.events.doc(eventId).collection('registrations').doc(user.uid).delete();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your event registration has been cancelled.')));
    } on FirebaseException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your registration could not be cancelled.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Events and programmes', style: TextStyle(fontWeight: FontWeight.w900))),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.events.where('status', isEqualTo: 'published').orderBy('startAt').limit(50).snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            final showMessage =
                snapshot.hasError || !snapshot.hasData || docs.isEmpty;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 2 + (showMessage ? 1 : docs.length),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 17),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Brand.backgroundRaised,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: Brand.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Brand.deepPurple,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.event_available_outlined,
                            color: Brand.purpleBright,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 13),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TACIA EVENTS & PROGRAMMES',
                                style: TextStyle(
                                  color: Brand.purpleBright,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: .9,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Discover. Participate. Excel.',
                                style: TextStyle(
                                  color: Brand.text,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Explore activities and reserve your place.',
                                style: TextStyle(
                                  color: Brand.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (index == 1) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/tacia/events/event_banner.jpg',
                        width: double.infinity,
                        height: 145,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('Events could not be loaded.'),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (docs.isEmpty) {
                  return const _EmptyEvents();
                }

                final document = docs[index - 2];
                final data = document.data();
                final rawDate = data['startAt'];
                final date = rawDate is Timestamp
                    ? DateFormat('d MMM yyyy · HH:mm').format(rawDate.toDate())
                    : 'Date to be announced';
                final rawEndDate = data['endAt'];
                final endDate = rawEndDate is Timestamp
                    ? DateFormat('d MMM yyyy · HH:mm').format(rawEndDate.toDate())
                    : '';
                final title = _string(data['title']).isEmpty ? 'TACIA programme' : _string(data['title']);
                final location = _string(data['location']);
                final meetingLink = _string(data['meetingLink']);
                final meetingPlatform = _string(data['meetingPlatform']);
                final meetingId = _string(data['meetingId']);
                final meetingPasscode = _string(data['meetingPasscode']);
                return Container(
                  margin: const EdgeInsets.only(bottom: 13),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(color: Brand.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: Brand.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Brand.deepPurple,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _string(data['type']).isEmpty
                                  ? 'TACIA PROGRAMME'
                                  : _string(data['type']).toUpperCase(),
                              style: const TextStyle(
                                color: Brand.purpleBright,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .6,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.arrow_outward_rounded,
                            color: Brand.muted,
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(title, style: const TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text(_string(data['description']), style: const TextStyle(color: Brand.muted, height: 1.5)),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: Brand.backgroundRaised,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Brand.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: Brand.purpleBright,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                date,
                                style: const TextStyle(
                                  color: Brand.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (endDate.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(Icons.schedule_outlined, size: 15, color: Brand.purple),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                'Ends: $endDate',
                                style: const TextStyle(fontSize: 12, color: Brand.muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (location.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 15, color: Brand.purple),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(location, style: const TextStyle(fontSize: 12, color: Brand.muted)),
                            ),
                          ],
                        ),
                      ],
                      if (meetingPlatform.isNotEmpty ||
                          meetingId.isNotEmpty ||
                          meetingPasscode.isNotEmpty ||
                          meetingLink.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Brand.backgroundRaised,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Brand.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (meetingPlatform.isNotEmpty)
                                Text(
                                  'ONLINE MEETING · $meetingPlatform',
                                  style: const TextStyle(
                                    color: Brand.purpleBright,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: .7,
                                  ),
                                ),
                              if (meetingId.isNotEmpty) ...[
                                const SizedBox(height: 9),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('MEETING ID',
                                            style: TextStyle(
                                              color: Brand.muted,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SelectableText(meetingId,
                                            style: const TextStyle(
                                              color: Brand.text,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Copy meeting ID',
                                      onPressed: () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: meetingId),
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Meeting ID copied.')),
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.copy_rounded,
                                        size: 17, color: Brand.purpleBright),
                                    ),
                                  ],
                                ),
                              ],
                              if (meetingPasscode.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('MEETING PASSCODE',
                                            style: TextStyle(
                                              color: Brand.muted,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SelectableText(meetingPasscode,
                                            style: const TextStyle(
                                              color: Brand.text,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Copy meeting passcode',
                                      onPressed: () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: meetingPasscode),
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Meeting passcode copied.')),
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.copy_rounded,
                                        size: 17, color: Brand.purpleBright),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (meetingLink.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                          decoration: BoxDecoration(
                            color: Brand.backgroundRaised,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: Brand.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.video_call_outlined, color: Brand.purpleBright, size: 19),
                              const SizedBox(width: 8),
                              Expanded(
                                child: SelectableText(
                                  meetingLink,
                                  style: const TextStyle(
                                    color: Brand.purpleBright,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copy meeting link',
                                visualDensity: VisualDensity.compact,
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: meetingLink));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Meeting link copied.')),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.copy_rounded, size: 17, color: Brand.purpleBright),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (AppServices.auth.currentUser != null)
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: AppServices.events.doc(document.id).collection('registrations').doc(AppServices.auth.currentUser!.uid).snapshots(),
                          builder: (context, registrationSnapshot) {
                            final registered = registrationSnapshot.data?.exists == true;
                            return Align(
                              alignment: Alignment.centerRight,
                              child: registered
                                  ? OutlinedButton.icon(
                                      onPressed: () => _withdraw(document.id, context),
                                      icon: const Icon(Icons.event_busy_outlined),
                                      label: const Text('Registered · Cancel'),
                                    )
                                  : OutlinedButton(onPressed: () => _register(document.id, context), child: const Text('Register')),
                            );
                          },
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
}

String _string(dynamic value) => value is String ? value : '';

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event_note_outlined, size: 48, color: Brand.purple),
              SizedBox(height: 14),
              Text('No published events yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              SizedBox(height: 7),
              Text('TACIA programmes and event registrations will appear here when published by the organisation.', textAlign: TextAlign.center, style: TextStyle(color: Brand.muted, height: 1.5)),
            ],
          ),
        ),
      );
}
