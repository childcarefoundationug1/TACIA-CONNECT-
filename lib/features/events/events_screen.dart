import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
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
            if (snapshot.hasError) return const Center(child: Text('Events could not be loaded.'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            if (snapshot.data!.docs.isEmpty) return const _EmptyEvents();
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final document = snapshot.data!.docs[index];
                final data = document.data();
                final rawDate = data['startAt'];
                final date = rawDate is Timestamp ? DateFormat('d MMM yyyy · HH:mm').format(rawDate.toDate()) : 'Date to be announced';
                final title = _string(data['title']).isEmpty ? 'TACIA programme' : _string(data['title']);
                final location = _string(data['location']);
                return Container(
                  margin: const EdgeInsets.only(bottom: 13),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: Brand.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_string(data['type']).isEmpty ? 'TACIA PROGRAMME' : _string(data['type']).toUpperCase(), style: const TextStyle(color: Brand.red, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)),
                      const SizedBox(height: 8),
                      Text(title, style: const TextStyle(fontSize: 19, color: Brand.deepPurple, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text(_string(data['description']), style: const TextStyle(color: Brand.muted, height: 1.5)),
                      const SizedBox(height: 13),
                      Row(children: [const Icon(Icons.calendar_today_outlined, size: 15, color: Brand.purple), const SizedBox(width: 7), Text(date, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))]),
                      if (location.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(children: [const Icon(Icons.location_on_outlined, size: 15, color: Brand.purple), const SizedBox(width: 7), Expanded(child: Text(location, style: const TextStyle(fontSize: 12, color: Brand.muted)))]),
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
