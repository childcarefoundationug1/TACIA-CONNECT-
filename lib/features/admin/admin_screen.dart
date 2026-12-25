import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../join/join_tacia_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _eventTitle = TextEditingController();
  final _eventDescription = TextEditingController();
  final _eventLocation = TextEditingController();
  final _eventType = TextEditingController();
  final _opportunityTitle = TextEditingController();
  final _opportunityDescription = TextEditingController();
  final _opportunityDeadline = TextEditingController();
  final _opportunityCategory = TextEditingController();
  DateTime? _eventDate;
  bool _busy = false;
  late final Future<bool> _adminAccessFuture;

  @override
  void initState() {
    super.initState();
    _adminAccessFuture = AppServices.isAdministrator();
  }

  Future<void> _createEvent() async {
    if (_eventTitle.text.trim().length < 3 || _eventDescription.text.trim().isEmpty || _eventDate == null || _busy) {
      _message('Enter an event title, description and start date.');
      return;
    }
    final published = await _runAdminAction(() => AppServices.events.add({
          'title': _eventTitle.text.trim(),
          'description': _eventDescription.text.trim(),
          'type': _eventType.text.trim().isEmpty ? 'TACIA PROGRAMME' : _eventType.text.trim(),
          'location': _eventLocation.text.trim(),
          'startAt': Timestamp.fromDate(_eventDate!),
          'status': 'published',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }));
    if (!published || !mounted) return;
    _eventTitle.clear();
    _eventDescription.clear();
    _eventLocation.clear();
    _eventType.clear();
    setState(() => _eventDate = null);
  }

  Future<void> _createOpportunity() async {
    if (_opportunityTitle.text.trim().length < 3 || _opportunityDescription.text.trim().isEmpty || _busy) {
      _message('Enter an opportunity title and description.');
      return;
    }
    final published = await _runAdminAction(() => AppServices.opportunities.add({
          'title': _opportunityTitle.text.trim(),
          'description': _opportunityDescription.text.trim(),
          'category': _opportunityCategory.text.trim().isEmpty ? 'OPPORTUNITY' : _opportunityCategory.text.trim(),
          'deadline': _opportunityDeadline.text.trim(),
          'status': 'published',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }));
    if (!published || !mounted) return;
    _opportunityTitle.clear();
    _opportunityDescription.clear();
    _opportunityDeadline.clear();
    _opportunityCategory.clear();
  }

  Future<bool> _runAdminAction<T>(Future<T> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _message('The item has been published.');
      return true;
    } on FirebaseException catch (error) {
      if (mounted) _message(error.code == 'permission-denied' ? 'Administrator permission was not accepted by Firebase.' : 'The action could not be completed.');
      return false;
    } catch (_) {
      if (mounted) _message('The action could not be completed.');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reviewApplication(String opportunityId, String uid, String status) async {
    try {
      await AppServices.opportunities.doc(opportunityId).collection('applications').doc(uid).update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) _message('Application status updated.');
    } on FirebaseException {
      if (mounted) _message('The application status could not be updated.');
    }
  }

  Future<void> _moderatePost(String id, String status) async {
    try {
      await AppServices.posts.doc(id).update({'status': status, 'moderatedAt': FieldValue.serverTimestamp()});
      if (mounted) _message(status == 'published' ? 'The update has been restored.' : 'The update has been hidden.');
    } on FirebaseException {
      if (mounted) _message('The moderation action could not be completed.');
    }
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: _eventDate ?? now, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 5));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_eventDate ?? now));
    if (time == null || !mounted) return;
    setState(() => _eventDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  void dispose() {
    _eventTitle.dispose();
    _eventDescription.dispose();
    _eventLocation.dispose();
    _eventType.dispose();
    _opportunityTitle.dispose();
    _opportunityDescription.dispose();
    _opportunityDeadline.dispose();
    _opportunityCategory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _adminAccessFuture,
        builder: (context, access) {
          if (access.connectionState != ConnectionState.done) {
            return const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: CircularProgressIndicator(color: Brand.purple),
              ),
            );
          }

          if (access.hasError || access.data != true) {
            return Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(title: const Text('Administrator access')),
              body: const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Text(
                    'Administrator access is required to open this dashboard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Brand.muted, height: 1.5),
                  ),
                ),
              ),
            );
          }

          return _buildDashboard(context);
        },
      );

  Widget _buildDashboard(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('TACIA administration', style: TextStyle(fontWeight: FontWeight.w900))),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('Publish an event', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _input(_eventTitle, 'Event title'),
            _input(_eventDescription, 'Description', lines: 3),
            _input(_eventType, 'Programme type'),
            _input(_eventLocation, 'Venue or online location'),
            OutlinedButton.icon(onPressed: _chooseDate, icon: const Icon(Icons.calendar_month), label: Text(_eventDate == null ? 'Choose event date and time' : _eventDate!.toLocal().toString().substring(0, 16))),
            const SizedBox(height: 8),
            FilledButton(onPressed: _busy ? null : _createEvent, child: const Text('Publish event')),
            const Divider(height: 36),
            const Text('Publish an opportunity', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _input(_opportunityTitle, 'Opportunity title'),
            _input(_opportunityDescription, 'Description', lines: 3),
            _input(_opportunityCategory, 'Opportunity category'),
            _input(_opportunityDeadline, 'Deadline (e.g. 15 March 2027)'),
            FilledButton.tonal(onPressed: _busy ? null : _createOpportunity, child: const Text('Publish opportunity')),
            const Divider(height: 36),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF171020),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.assignment_ind_outlined, color: Brand.purpleBright),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'JOIN TACIA applications',
                          style: TextStyle(
                            color: Brand.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Review applications from participants, mentors, volunteers, partners, sponsors and TACIA clubs. View applicant details and update application decisions.',
                    style: TextStyle(
                      color: Brand.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AdminTaciaApplicationsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.people_alt_outlined),
                      label: const Text('Review JOIN TACIA applications'),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 36),
            const Text('Opportunity applications', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: AppServices.opportunities.orderBy('createdAt', descending: true).limit(30).snapshots(),
              builder: (context, opportunitySnapshot) {
                if (opportunitySnapshot.hasError) return const Text('Opportunity application records are unavailable.');
                if (!opportunitySnapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (opportunitySnapshot.data!.docs.isEmpty) return const Text('No opportunities have been published.', style: TextStyle(color: Brand.muted));
                return Column(
                  children: opportunitySnapshot.data!.docs.map((opportunity) {
                    final opportunityData = opportunity.data();
                    final opportunityTitle = opportunityData['title'] is String ? opportunityData['title'] as String : 'Opportunity';
                    return ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(opportunityTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
                      children: [
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: opportunity.reference.collection('applications').orderBy('createdAt', descending: true).limit(100).snapshots(),
                          builder: (context, applicationSnapshot) {
                            if (applicationSnapshot.hasError) return const ListTile(title: Text('Applications could not be loaded.'));
                            if (!applicationSnapshot.hasData) return const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator());
                            if (applicationSnapshot.data!.docs.isEmpty) return const ListTile(title: Text('No applications yet.', style: TextStyle(color: Brand.muted)));
                            return Column(
                              children: applicationSnapshot.data!.docs.map((application) {
                                final applicationData = application.data();
                                final status = applicationData['status'] is String
                                    ? applicationData['status'] as String
                                    : 'submitted';
                                return ListTile(
                                  dense: true,
                                  title: Text('Member ${application.id}', maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text(status.replaceAll('_', ' ').toUpperCase()),
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Update application status',
                                    onSelected: (value) => _reviewApplication(opportunity.id, application.id, value),
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(value: 'under_review', child: Text('Under review')),
                                      PopupMenuItem(value: 'accepted', child: Text('Accept')),
                                      PopupMenuItem(value: 'declined', child: Text('Decline')),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
            const Divider(height: 36),
            const Text('Community moderation', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: AppServices.posts.orderBy('createdAt', descending: true).limit(50).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Text('Community moderation data is unavailable.');
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.docs.isEmpty) return const Text('There are no community updates to review.', style: TextStyle(color: Brand.muted));
                return Column(
                  children: snapshot.data!.docs.map((document) {
                    final data = document.data();
                    final status = data['status'] is String ? data['status'] as String : 'unknown';
                    final body = data['body'] is String ? data['body'] as String : '';
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(side: const BorderSide(color: Brand.border), borderRadius: BorderRadius.circular(13)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [Expanded(child: Text(data['displayName'] is String ? data['displayName'] as String : 'TACIA member', style: const TextStyle(fontWeight: FontWeight.w800))), Text(status.toUpperCase(), style: const TextStyle(color: Brand.muted, fontSize: 10, fontWeight: FontWeight.w800))]),
                            const SizedBox(height: 7),
                            Text(body, maxLines: 4, overflow: TextOverflow.ellipsis),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _moderatePost(document.id, status == 'published' ? 'hidden' : 'published'),
                                child: Text(status == 'published' ? 'Hide update' : 'Restore update'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text('This console is available only to accounts with a trusted Firebase admin custom claim. Do not assign administrator claims from the mobile app.', style: TextStyle(color: Brand.muted, fontSize: 11, height: 1.5)),
          ],
        ),
      );
}

Widget _input(TextEditingController controller, String label, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(controller: controller, minLines: lines, maxLines: lines, decoration: InputDecoration(labelText: label)),
    );
