import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import 'admin_tacia_applications_screen.dart';
import '../programmes/programme_data.dart';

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
  final _eventMeetingLink = TextEditingController();
  final _eventMeetingId = TextEditingController();
  final _eventMeetingPasscode = TextEditingController();
  String _eventMeetingPlatform = 'Zoom';
  final _opportunityTitle = TextEditingController();
  final _opportunityDescription = TextEditingController();
  final _opportunityDeadline = TextEditingController();
  final _opportunityCategory = TextEditingController();
  final _announcementTitle = TextEditingController();
  final _announcementDescription = TextEditingController();
  String _announcementCategory = 'GENERAL NOTICE';
  DateTime? _eventDate;
  DateTime? _eventEndDate;
  bool _busy = false;
  late final Future<bool> _adminAccessFuture;

  @override
  void initState() {
    super.initState();
    _adminAccessFuture = AppServices.isAdministrator();
  }

  Future<void> _createEvent() async {
    if (_eventTitle.text.trim().length < 3 ||
        _eventDescription.text.trim().isEmpty ||
        _eventDate == null ||
        (_eventEndDate != null && !_eventEndDate!.isAfter(_eventDate!)) ||
        _busy) {
      _message('Enter an event title, description and start date.');
      return;
    }

    final meetingLink = _eventMeetingLink.text.trim();
    if (meetingLink.isNotEmpty &&
        !(meetingLink.startsWith('https://') ||
          meetingLink.startsWith('http://'))) {
      _message('Enter a valid meeting link beginning with https:// or http://.');
      return;
    }

    final published = await _runAdminAction(() => AppServices.events.add({
          'title': _eventTitle.text.trim(),
          'description': _eventDescription.text.trim(),
          'type': _eventType.text.trim().isEmpty ? 'TACIA PROGRAMME' : _eventType.text.trim(),
          'location': _eventLocation.text.trim(),
          'startAt': Timestamp.fromDate(_eventDate!),
          if (_eventEndDate != null)
            'endAt': Timestamp.fromDate(_eventEndDate!),
          if (_eventMeetingLink.text.trim().isNotEmpty)
            'meetingLink': _eventMeetingLink.text.trim(),
          if (_eventMeetingLink.text.trim().isNotEmpty ||
              _eventMeetingId.text.trim().isNotEmpty ||
              _eventMeetingPasscode.text.trim().isNotEmpty)
            'meetingPlatform': _eventMeetingPlatform,
          if (_eventMeetingId.text.trim().isNotEmpty)
            'meetingId': _eventMeetingId.text.trim(),
          if (_eventMeetingPasscode.text.trim().isNotEmpty)
            'meetingPasscode': _eventMeetingPasscode.text.trim(),
          'status': 'published',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }));
    if (!published || !mounted) return;
    _eventTitle.clear();
    _eventDescription.clear();
    _eventLocation.clear();
    _eventType.clear();
    _eventMeetingLink.clear();
    _eventMeetingId.clear();
    _eventMeetingPasscode.clear();
    _eventMeetingPlatform = 'Zoom';
    setState(() {
      _eventDate = null;
      _eventEndDate = null;
    });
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

  Future<void> _createAnnouncement() async {
    if (_announcementTitle.text.trim().length < 3 ||
        _announcementDescription.text.trim().isEmpty ||
        _busy) {
      _message('Enter an announcement title and description.');
      return;
    }

    final published = await _runAdminAction(
      () => AppServices.announcements.add({
        'title': _announcementTitle.text.trim(),
        'description': _announcementDescription.text.trim(),
        'category': _announcementCategory,
        'status': 'published',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );

    if (!published || !mounted) return;

    _announcementTitle.clear();
    _announcementDescription.clear();
    setState(() => _announcementCategory = 'GENERAL NOTICE');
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


  Future<DateTime?> _pickEventDateTime(
    BuildContext pickerContext,
    DateTime? current,
  ) async {
    final now = DateTime.now();
    final initial = current ?? now;

    final date = await showDatePicker(
      context: pickerContext,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !pickerContext.mounted) return null;

    final time = await showTimePicker(
      context: pickerContext,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !pickerContext.mounted) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _chooseEndDate() async {
    final selected = await _pickEventDateTime(context, _eventEndDate);
    if (selected != null && mounted) {
      setState(() => _eventEndDate = selected);
    }
  }

  Future<void> _editEvent(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final data = document.data() ?? {};
    final title = TextEditingController(text: data['title'] is String ? data['title'] as String : '');
    final description = TextEditingController(text: data['description'] is String ? data['description'] as String : '');
    final type = TextEditingController(text: data['type'] is String ? data['type'] as String : '');
    final location = TextEditingController(text: data['location'] is String ? data['location'] as String : '');
    final meetingLink = TextEditingController(text: data['meetingLink'] is String ? data['meetingLink'] as String : '');
    final meetingId = TextEditingController(text: data['meetingId'] is String ? data['meetingId'] as String : '');
    final meetingPasscode = TextEditingController(text: data['meetingPasscode'] is String ? data['meetingPasscode'] as String : '');
    String editedMeetingPlatform = data['meetingPlatform'] is String
        ? data['meetingPlatform'] as String
        : 'Zoom';
    const meetingPlatforms = [
      'Zoom',
      'Google Meet',
      'Microsoft Teams',
      'WhatsApp',
      'Facebook Live',
      'YouTube Live',
      'Other',
    ];

    DateTime? editedStartAt =
        data['startAt'] is Timestamp ? (data['startAt'] as Timestamp).toDate() : null;
    DateTime? editedEndAt =
        data['endAt'] is Timestamp ? (data['endAt'] as Timestamp).toDate() : null;

    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, refreshDialog) => AlertDialog(
            title: const Text('Edit event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: title, decoration: const InputDecoration(labelText: 'Event title')),
                  TextField(controller: description, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'Description')),
                  TextField(controller: type, decoration: const InputDecoration(labelText: 'Programme type')),
                  TextField(controller: location, decoration: const InputDecoration(labelText: 'Venue or online location')),
                  DropdownButtonFormField<String>(
                    value: meetingPlatforms.contains(editedMeetingPlatform)
                        ? editedMeetingPlatform
                        : 'Other',
                    decoration: const InputDecoration(
                      labelText: 'Meeting platform',
                    ),
                    items: meetingPlatforms.map((platform) {
                      return DropdownMenuItem(
                        value: platform,
                        child: Text(platform),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        refreshDialog(() => editedMeetingPlatform = value);
                      }
                    },
                  ),
                  TextField(
                    controller: meetingLink,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Meeting invitation link (optional)',
                      hintText: 'https://...',
                    ),
                  ),
                  TextField(
                    controller: meetingId,
                    decoration: const InputDecoration(
                      labelText: 'Meeting ID (optional)',
                    ),
                  ),
                  TextField(
                    controller: meetingPasscode,
                    decoration: const InputDecoration(
                      labelText: 'Meeting passcode (optional)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await _pickEventDateTime(dialogContext, editedStartAt);
                      if (selected != null) {
                        refreshDialog(() => editedStartAt = selected);
                      }
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      editedStartAt == null
                          ? 'Choose start date and time'
                          : 'Starts: ${editedStartAt!.toLocal().toString().substring(0, 16)}',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await _pickEventDateTime(dialogContext, editedEndAt);
                      if (selected != null) {
                        refreshDialog(() => editedEndAt = selected);
                      }
                    },
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(
                      editedEndAt == null
                          ? 'Add end date and time (optional)'
                          : 'Ends: ${editedEndAt!.toLocal().toString().substring(0, 16)}',
                    ),
                  ),
                  if (editedEndAt != null)
                    TextButton(
                      onPressed: () => refreshDialog(() => editedEndAt = null),
                      child: const Text('Remove end date'),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
      );

      if (save != true) return;
      if (title.text.trim().length < 3 ||
          description.text.trim().isEmpty ||
          editedStartAt == null ||
          (editedEndAt != null && !editedEndAt!.isAfter(editedStartAt!))) {
        _message('Check the title, description and event dates.');
        return;
      }

      final link = meetingLink.text.trim();
      if (link.isNotEmpty &&
          !(link.startsWith('https://') || link.startsWith('http://'))) {
        _message('Enter a valid meeting link beginning with https:// or http://.');
        return;
      }

      await document.reference.update({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'type': type.text.trim().isEmpty ? 'TACIA PROGRAMME' : type.text.trim(),
        'location': location.text.trim(),
        'startAt': Timestamp.fromDate(editedStartAt!),
        'endAt': editedEndAt == null
            ? FieldValue.delete()
            : Timestamp.fromDate(editedEndAt!),
        'meetingLink': link.isEmpty ? FieldValue.delete() : link,
        'meetingPlatform':
            link.isEmpty && meetingId.text.trim().isEmpty &&
                    meetingPasscode.text.trim().isEmpty
                ? FieldValue.delete()
                : editedMeetingPlatform,
        'meetingId': meetingId.text.trim().isEmpty
            ? FieldValue.delete()
            : meetingId.text.trim(),
        'meetingPasscode': meetingPasscode.text.trim().isEmpty
            ? FieldValue.delete()
            : meetingPasscode.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) _message('Event details updated.');
    } on FirebaseException {
      if (mounted) _message('The event could not be updated.');
    } finally {
      title.dispose();
      description.dispose();
      type.dispose();
      location.dispose();
      meetingLink.dispose();
      meetingId.dispose();
      meetingPasscode.dispose();
    }
  }

  Future<void> _editOpportunity(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final data = document.data() ?? {};
    final title = TextEditingController(text: data['title'] is String ? data['title'] as String : '');
    final description = TextEditingController(text: data['description'] is String ? data['description'] as String : '');
    final category = TextEditingController(text: data['category'] is String ? data['category'] as String : '');
    final deadline = TextEditingController(text: data['deadline'] is String ? data['deadline'] as String : '');

    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Edit opportunity'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: title, decoration: const InputDecoration(labelText: 'Opportunity title')),
                TextField(controller: description, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'Description')),
                TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
                TextField(controller: deadline, decoration: const InputDecoration(labelText: 'Deadline')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save changes'),
            ),
          ],
        ),
      );

      if (save != true) return;
      if (title.text.trim().length < 3 || description.text.trim().isEmpty) {
        _message('Enter a valid opportunity title and description.');
        return;
      }

      await document.reference.update({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'category': category.text.trim().isEmpty ? 'OPPORTUNITY' : category.text.trim(),
        'deadline': deadline.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) _message('Opportunity details updated.');
    } on FirebaseException {
      if (mounted) _message('The opportunity could not be updated.');
    } finally {
      title.dispose();
      description.dispose();
      category.dispose();
      deadline.dispose();
    }
  }

  Future<void> _updateEventStatus(String id, String status) async {
    try {
      await AppServices.events.doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        _message(status == 'published'
            ? 'Event published.'
            : 'Event cancelled and removed from the public events list.');
      }
    } on FirebaseException {
      if (mounted) _message('The event status could not be changed.');
    }
  }

  Future<void> _updateOpportunityStatus(String id, String status) async {
    try {
      await AppServices.opportunities.doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        _message(status == 'published'
            ? 'Opportunity reopened and published.'
            : 'Opportunity closed and removed from the public opportunities list.');
      }
    } on FirebaseException {
      if (mounted) _message('The opportunity status could not be changed.');
    }
  }

  Widget _eventManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MANAGE EVENTS & REGISTRATIONS',
          style: TextStyle(
            color: Brand.purpleBright,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 9),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.events.orderBy('startAt', descending: true).limit(50).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Event records could not be loaded.');
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final events = snapshot.data!.docs;
            if (events.isEmpty) {
              return const Text('No event records yet.', style: TextStyle(color: Brand.muted));
            }

            return Column(
              children: events.map((event) {
                final data = event.data();
                final title = data['title'] is String ? data['title'] as String : 'TACIA event';
                final status = data['status'] is String ? data['status'] as String : 'unknown';

                return Card(
                  elevation: 0,
                  color: Brand.surface,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Brand.border),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 13),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      'STATUS: ${status.toUpperCase()}',
                      style: const TextStyle(color: Brand.muted, fontSize: 10),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: Wrap(
                          spacing: 7,
                          children: [
                            TextButton.icon(
                              onPressed: () => _editEvent(event),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text('Edit'),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Change event status',
                              onSelected: (value) => _updateEventStatus(event.id, value),
                              itemBuilder: (_) => [
                                if (status != 'published')
                                  const PopupMenuItem(value: 'published', child: Text('Publish / restore')),
                                if (status == 'published')
                                  const PopupMenuItem(value: 'cancelled', child: Text('Cancel event')),
                              ],
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.more_horiz, size: 18),
                                    SizedBox(width: 5),
                                    Text('Status'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(13, 12, 13, 4),
                        child: Row(
                          children: [
                            const Icon(Icons.people_outline, color: Brand.purpleBright, size: 18),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'EVENT REGISTRATIONS',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7),
                              ),
                            ),
                            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                              stream: event.reference.collection('registrations').snapshots(),
                              builder: (context, registrationSnapshot) {
                                final count = registrationSnapshot.data?.docs.length;
                                return Text(
                                  count == null ? '—' : '$count registered',
                                  style: const TextStyle(color: Brand.purpleBright, fontSize: 11, fontWeight: FontWeight.w800),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: event.reference.collection('registrations').orderBy('createdAt', descending: true).limit(100).snapshots(),
                        builder: (context, registrationSnapshot) {
                          if (registrationSnapshot.hasError) {
                            return const ListTile(title: Text('Registration records could not be loaded.'));
                          }
                          if (!registrationSnapshot.hasData) {
                            return const Padding(
                              padding: EdgeInsets.all(12),
                              child: LinearProgressIndicator(),
                            );
                          }
                          final registrations = registrationSnapshot.data!.docs;
                          if (registrations.isEmpty) {
                            return const ListTile(
                              title: Text('No registrations yet.', style: TextStyle(color: Brand.muted)),
                            );
                          }

                          return Column(
                            children: registrations.map((registration) {
                              final uid = registration.id;
                              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                stream: AppServices.users.doc(uid).snapshots(),
                                builder: (context, memberSnapshot) {
                                  final member = memberSnapshot.data?.data() ?? {};
                                  final name = member['displayName'] is String &&
                                          (member['displayName'] as String).trim().isNotEmpty
                                      ? (member['displayName'] as String).trim()
                                      : 'TACIA member';
                                  final email = member['email'] is String ? member['email'] as String : '';

                                  return ListTile(
                                    dense: true,
                                    leading: const CircleAvatar(
                                      backgroundColor: Brand.deepPurple,
                                      child: Icon(Icons.person_outline, color: Brand.purpleBright, size: 18),
                                    ),
                                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: email.isEmpty ? null : Text(email),
                                  );
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _opportunityManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MANAGE OPPORTUNITIES',
          style: TextStyle(
            color: Brand.purpleBright,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 9),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.opportunities.orderBy('createdAt', descending: true).limit(60).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Opportunity records could not be loaded.');
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final opportunities = snapshot.data!.docs;
            if (opportunities.isEmpty) {
              return const Text('No opportunity records yet.', style: TextStyle(color: Brand.muted));
            }

            return Column(
              children: opportunities.map((opportunity) {
                final data = opportunity.data();
                final title = data['title'] is String ? data['title'] as String : 'Opportunity';
                final status = data['status'] is String ? data['status'] as String : 'unknown';

                return Card(
                  elevation: 0,
                  color: Brand.surface,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Brand.border),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      'STATUS: ${status.toUpperCase()}',
                      style: const TextStyle(color: Brand.muted, fontSize: 10),
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Manage opportunity',
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editOpportunity(opportunity);
                        } else {
                          _updateOpportunityStatus(opportunity.id, value);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit details')),
                        if (status != 'published')
                          const PopupMenuItem(value: 'published', child: Text('Publish / reopen')),
                        if (status == 'published')
                          const PopupMenuItem(value: 'closed', child: Text('Close opportunity')),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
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
    _eventMeetingLink.dispose();
    _eventMeetingId.dispose();
    _eventMeetingPasscode.dispose();
    _opportunityTitle.dispose();
    _opportunityDescription.dispose();
    _opportunityDeadline.dispose();
    _opportunityCategory.dispose();
    _announcementTitle.dispose();
    _announcementDescription.dispose();
    super.dispose();
  }

  Future<void> _updateTalentStatus(String uid, String status) async {
    if (_busy) return;

    setState(() => _busy = true);
    try {
      await AppServices.talents.doc(uid).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _message(status == 'published'
            ? 'Talent profile restored and published.'
            : 'Talent profile hidden from Explore.');
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _message(error.code == 'permission-denied'
            ? 'Firebase did not authorize this administrator action.'
            : 'The talent profile could not be updated.');
      }
    } catch (_) {
      if (mounted) _message('The talent profile could not be updated.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _talentManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 36),
        const Text(
          'TALENT MANAGEMENT',
          style: TextStyle(
            fontSize: 11,
            color: Brand.purpleBright,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Review member talent profiles',
          style: TextStyle(
            fontSize: 19,
            color: Brand.text,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Manage which talent profiles are visible in Explore. '
          'Hiding a profile does not delete the member account or profile.',
          style: TextStyle(
            color: Brand.muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.talents
              .orderBy('updatedAt', descending: true)
              .limit(100)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'Talent profiles could not be loaded.',
                style: TextStyle(color: Brand.muted),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final documents = snapshot.data!.docs;
            if (documents.isEmpty) {
              return const Text(
                'No talent profiles have been created yet.',
                style: TextStyle(color: Brand.muted),
              );
            }

            return Column(
              children: documents.map((document) {
                final data = document.data();
                final status = data['status'] is String
                    ? data['status'] as String
                    : 'unknown';
                final published = status == 'published';
                final name = data['displayName'] is String
                    ? data['displayName'] as String
                    : 'TACIA member';
                final headline = data['headline'] is String
                    ? data['headline'] as String
                    : '';
                final location = data['location'] is String
                    ? data['location'] as String
                    : '';
                final bio = data['bio'] is String
                    ? data['bio'] as String
                    : '';
                final categories = data['categories'] is List
                    ? (data['categories'] as List)
                        .whereType<String>()
                        .toList()
                    : <String>[];

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Brand.border),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: StreamBuilder<
                      DocumentSnapshot<Map<String, dynamic>>>(
                    stream: AppServices.users
                        .doc(document.id)
                        .snapshots(),
                    builder: (context, userSnapshot) {
                      final userData = userSnapshot.data?.data() ?? {};
                      final email = userData['email'] is String
                          ? userData['email'] as String
                          : '';

                      return ExpansionTile(
                        leading: const CircleAvatar(
                          backgroundColor: Brand.deepPurple,
                          child: Icon(
                            Icons.person_outline,
                            color: Brand.purpleBright,
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            color: Brand.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (headline.isNotEmpty) Text(headline),
                              if (email.isNotEmpty)
                                Text(
                                  email,
                                  style: const TextStyle(
                                    color: Brand.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              const SizedBox(height: 5),
                              Text(
                                published ? 'PUBLISHED' : status.toUpperCase(),
                                style: TextStyle(
                                  color: published
                                      ? const Color(0xFF91D8AC)
                                      : Brand.muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        children: [
                          if (location.isNotEmpty)
                            _talentDetail('Location', location),
                          if (bio.isNotEmpty)
                            _talentDetail('About', bio),
                          if (categories.isNotEmpty)
                            _talentDetail(
                              'Talent categories',
                              categories.join(', '),
                            ),
                          _talentDetail('Member ID', document.id),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: PopupMenuButton<String>(
                              enabled: !_busy,
                              onSelected: (value) =>
                                  _updateTalentStatus(document.id, value),
                              itemBuilder: (context) => [
                                if (!published)
                                  const PopupMenuItem(
                                    value: 'published',
                                    child: Text('Publish / restore profile'),
                                  ),
                                if (published)
                                  const PopupMenuItem(
                                    value: 'hidden',
                                    child: Text('Hide profile'),
                                  ),
                              ],
                              child: TextButton.icon(
                                onPressed: null,
                                icon: Icon(
                                  published
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                label: Text(
                                  published ? 'Hide profile' : 'Restore profile',
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _talentDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Brand.purpleBright,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Brand.text,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }



  Future<void> _loadDefaultProgrammes() async {
    if (_busy) return;

    setState(() => _busy = true);
    try {
      final existing = await AppServices.programmes.get();
      final existingIds = existing.docs.map((doc) => doc.id).toSet();
      final missing = programmeDefaults
          .where((programme) => !existingIds.contains(programme.id))
          .toList();

      if (missing.isEmpty) {
        if (mounted) {
          _message('All eight programme records already exist. Nothing was overwritten.');
        }
        return;
      }

      final batch = AppServices.db.batch();
      for (final programme in missing) {
        final reference = AppServices.programmes.doc(programme.id);
        batch.set(reference, {
          ...programme.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (mounted) {
        _message('${missing.length} missing programme(s) loaded. Existing records were preserved.');
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _message(error.code == 'permission-denied'
            ? 'Firebase did not authorize this administrator action.'
            : 'The original programmes could not be loaded.');
      }
    } catch (_) {
      if (mounted) _message('The original programmes could not be loaded.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editProgramme(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final original = programmeDefaults.firstWhere(
      (item) => item.id == document.id,
      orElse: () => programmeDefaults.first,
    );
    final current = ProgrammeArea.fromMap(
      document.id,
      document.data() ?? {},
      fallback: original,
    );

    final title = TextEditingController(text: current.title);
    final detail = TextEditingController(text: current.detail);
    final overview = TextEditingController(text: current.overview);
    final objectives = TextEditingController(
      text: current.objectives.join('\n'),
    );
    final activities = TextEditingController(
      text: current.activities.join('\n'),
    );
    final participants = TextEditingController(text: current.participants);

    ProgrammeArea? edited;

    try {
      edited = await showDialog<ProgrammeArea>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF171020),
          title: Text(
            'Edit ${current.title}',
            style: const TextStyle(
              color: Brand.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _programmeEditField(title, 'Programme title'),
                  _programmeEditField(detail, 'Short description'),
                  _programmeEditField(
                    overview,
                    'Full programme overview',
                    maxLines: 5,
                  ),
                  _programmeEditField(
                    objectives,
                    'Objectives — one per line',
                    maxLines: 6,
                  ),
                  _programmeEditField(
                    activities,
                    'Activities — one per line',
                    maxLines: 6,
                  ),
                  _programmeEditField(
                    participants,
                    'Who can participate?',
                    maxLines: 4,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().length < 3 ||
                    detail.text.trim().isEmpty ||
                    overview.text.trim().isEmpty ||
                    participants.text.trim().isEmpty) {
                  _message('Complete the title, descriptions and participant information.');
                  return;
                }

                List<String> readLines(String value) => value
                    .split('\n')
                    .map((line) => line.trim())
                    .where((line) => line.isNotEmpty)
                    .toList();

                Navigator.pop(
                  dialogContext,
                  current.copyWith(
                    title: title.text.trim(),
                    detail: detail.text.trim(),
                    overview: overview.text.trim(),
                    objectives: readLines(objectives.text),
                    activities: readLines(activities.text),
                    participants: participants.text.trim(),
                  ),
                );
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      );
    } finally {
      title.dispose();
      detail.dispose();
      overview.dispose();
      objectives.dispose();
      activities.dispose();
      participants.dispose();
    }

    if (edited == null || !mounted || _busy) return;

    setState(() => _busy = true);
    try {
      await AppServices.programmes.doc(document.id).update({
        ...edited.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) _message('Programme changes saved successfully.');
    } on FirebaseException catch (error) {
      if (mounted) {
        _message(error.code == 'permission-denied'
            ? 'Firebase did not authorize this administrator action.'
            : 'Programme changes could not be saved.');
      }
    } catch (_) {
      if (mounted) _message('Programme changes could not be saved.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _programmeEditField(
    TextEditingController controller,
    String label, {
    int maxLines = 2,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        minLines: maxLines == 1 ? 1 : 2,
        maxLines: maxLines,
        style: const TextStyle(color: Brand.text, fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Brand.muted, fontSize: 12),
          filled: true,
          fillColor: const Color(0xFF0D0B15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.purpleBright),
          ),
        ),
      ),
    );
  }

  Future<void> _updateProgrammeStatus(
    String id,
    String status,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);
    try {
      await AppServices.programmes.doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _message(status == 'published'
            ? 'Programme published and visible to members.'
            : 'Programme hidden from the public screen.');
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _message(error.code == 'permission-denied'
            ? 'Firebase did not authorize this administrator action.'
            : 'Programme status could not be updated.');
      }
    } catch (_) {
      if (mounted) _message('Programme status could not be updated.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _programmeManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Programme management',
          style: TextStyle(
            color: Brand.text,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Manage TACIA’s eight programme areas. Edit their descriptions, objectives, activities and participation information, or control public visibility.',
          style: TextStyle(
            color: Brand.muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(15),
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
                  Icon(
                    Icons.library_add_outlined,
                    color: Brand.purpleBright,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Original programme library',
                      style: TextStyle(
                        color: Brand.text,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              const Text(
                'Load the eight original TACIA programmes. This action creates missing records only and never replaces existing edits or visibility settings.',
                style: TextStyle(
                  color: Brand.muted,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _loadDefaultProgrammes,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('LOAD ORIGINAL 8 PROGRAMMES'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.programmes.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Programme records could not be loaded.',
                  style: TextStyle(color: Brand.muted),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(18),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final documents = {
              for (final document in snapshot.data!.docs)
                document.id: document,
            };

            return Column(
              children: programmeDefaults.map((original) {
                final document = documents[original.id];

                if (document == null) {
                  return Card(
                    color: const Color(0xFF100D19),
                    child: ListTile(
                      leading: Icon(
                        original.icon,
                        color: Brand.purpleBright,
                      ),
                      title: Text(
                        original.title,
                        style: const TextStyle(
                          color: Brand.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: const Text(
                        'Not loaded into the programme library yet.',
                        style: TextStyle(color: Brand.muted, fontSize: 11),
                      ),
                    ),
                  );
                }

                final area = ProgrammeArea.fromMap(
                  original.id,
                  document.data(),
                  fallback: original,
                );

                return Card(
                  color: const Color(0xFF100D19),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Brand.border),
                  ),
                  child: ExpansionTile(
                    leading: Icon(
                      area.icon,
                      color: Brand.purpleBright,
                    ),
                    title: Text(
                      area.title,
                      style: const TextStyle(
                        color: Brand.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      area.isPublished ? 'PUBLISHED' : 'HIDDEN',
                      style: TextStyle(
                        color: area.isPublished
                            ? Brand.purpleBright
                            : Brand.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          area.detail,
                          style: const TextStyle(
                            color: Brand.muted,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => _editProgramme(document),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text('EDIT'),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => _updateProgrammeStatus(
                                        original.id,
                                        area.isPublished
                                            ? 'hidden'
                                            : 'published',
                                      ),
                              icon: Icon(
                                area.isPublished
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 17,
                              ),
                              label: Text(
                                area.isPublished ? 'HIDE' : 'PUBLISH',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 18),
        const Divider(height: 25),
      ],
    );
  }

  Widget _overviewMetric({
    required String title,
    required IconData icon,
    required Stream<QuerySnapshot<Map<String, dynamic>>> stream,
    required String Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) subtitle,
  }) {
    return SizedBox(
      width: 155,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          final loading = !snapshot.hasData && !snapshot.hasError;
          final docs = snapshot.data?.docs ?? [];

          return Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFF171020),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Brand.purpleBright, size: 20),
                const SizedBox(height: 10),
                Text(
                  loading ? '—' : snapshot.hasError ? '!' : '${docs.length}',
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  snapshot.hasError
                      ? 'Data unavailable'
                      : loading
                          ? 'Loading live data…'
                          : subtitle(docs),
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _overviewSection() {
    int countStatus(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      String status,
    ) {
      return docs.where((doc) => doc.data()['status'] == status).length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DASHBOARD OVERVIEW',
          style: TextStyle(
            fontSize: 11,
            color: Brand.purpleBright,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Live activity across TACIA',
          style: TextStyle(
            color: Brand.text,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _overviewMetric(
              title: 'Talent profiles',
              icon: Icons.people_alt_outlined,
              stream: AppServices.talents.snapshots(),
              subtitle: (docs) =>
                  '${countStatus(docs, 'published')} published • '
                  '${countStatus(docs, 'hidden')} hidden',
            ),
            _overviewMetric(
              title: 'Events',
              icon: Icons.event_outlined,
              stream: AppServices.events.snapshots(),
              subtitle: (docs) =>
                  '${countStatus(docs, 'published')} published',
            ),
            _overviewMetric(
              title: 'Opportunities',
              icon: Icons.work_outline,
              stream: AppServices.opportunities.snapshots(),
              subtitle: (docs) =>
                  '${countStatus(docs, 'published')} published',
            ),
            _overviewMetric(
              title: 'JOIN TACIA applications',
              icon: Icons.assignment_ind_outlined,
              stream: AppServices.db
                  .collection('tacia_applications')
                  .snapshots(),
              subtitle: (_) => 'Submitted applications',
            ),
            _overviewMetric(
              title: 'Community updates',
              icon: Icons.forum_outlined,
              stream: AppServices.posts.snapshots(),
              subtitle: (docs) =>
                  '${countStatus(docs, 'published')} published • '
                  '${countStatus(docs, 'hidden')} hidden',
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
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
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF211632),
                    Color(0xFF120E1C),
                    Color(0xFF0D0B15),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Brand.purple.withValues(alpha: 0.55)),
                boxShadow: [
                  BoxShadow(
                    color: Brand.purple.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Brand.purple.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: Brand.purpleBright,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TACIA CONTROL CENTRE',
                              style: TextStyle(
                                color: Brand.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'ADMINISTRATOR WORKSPACE',
                              style: TextStyle(
                                color: Brand.purpleBright,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Manage TACIA operations.',
                    style: TextStyle(
                      color: Brand.text,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Publish official announcements, opportunities and events, '
                    'review applications, and oversee community activity.',
                    style: TextStyle(
                      color: Brand.muted,
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7651A8).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Brand.purple.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: Brand.purpleBright,
                          size: 14,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'SECURE ADMIN ACCESS',
                          style: TextStyle(
                            color: Brand.purpleBright,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            _overviewSection(),
            const Text(
              'EVENT MANAGEMENT',
              style: TextStyle(
                fontSize: 11,
                color: Brand.purpleBright,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text('Publish an event', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _input(_eventTitle, 'Event title'),
            _input(_eventDescription, 'Description', lines: 3),
            _input(_eventType, 'Programme type'),
            _input(_eventLocation, 'Venue or online location'),
            DropdownButtonFormField<String>(
              value: _eventMeetingPlatform,
              decoration: const InputDecoration(
                labelText: 'Meeting platform',
              ),
              items: const [
                'Zoom',
                'Google Meet',
                'Microsoft Teams',
                'WhatsApp',
                'Facebook Live',
                'YouTube Live',
                'Other',
              ].map((platform) {
                return DropdownMenuItem(
                  value: platform,
                  child: Text(platform),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _eventMeetingPlatform = value);
                }
              },
            ),
            _input(_eventMeetingLink, 'Meeting invitation link (optional)'),
            _input(_eventMeetingId, 'Meeting ID (optional)'),
            _input(_eventMeetingPasscode, 'Meeting passcode (optional)'),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(_eventDate == null
                  ? 'Choose event start date and time'
                  : 'Starts: ${_eventDate!.toLocal().toString().substring(0, 16)}'),
            ),
            const SizedBox(height: 5),
            OutlinedButton.icon(
              onPressed: _chooseEndDate,
              icon: const Icon(Icons.event_available_outlined),
              label: Text(_eventEndDate == null
                  ? 'Add end date and time (optional)'
                  : 'Ends: ${_eventEndDate!.toLocal().toString().substring(0, 16)}'),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _busy ? null : _createEvent, child: const Text('Publish event')),
            const SizedBox(height: 24),
            _eventManagementSection(),
            const Divider(height: 36),
            const Text('Publish an opportunity', style: TextStyle(fontSize: 19, color: Brand.text, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _input(_opportunityTitle, 'Opportunity title'),
            _input(_opportunityDescription, 'Description', lines: 3),
            _input(_opportunityCategory, 'Opportunity category'),
            _input(_opportunityDeadline, 'Deadline (e.g. 15 March 2027)'),
            FilledButton.tonal(onPressed: _busy ? null : _createOpportunity, child: const Text('Publish opportunity')),
            const SizedBox(height: 24),
            const Divider(height: 36),
            const Text(
              'ANNOUNCEMENT MANAGEMENT',
              style: TextStyle(
                fontSize: 11,
                color: Brand.purpleBright,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Publish an official announcement',
              style: TextStyle(
                fontSize: 19,
                color: Brand.text,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            _input(_announcementTitle, 'Announcement title'),
            _input(_announcementDescription, 'Announcement message', lines: 5),
            DropdownButtonFormField<String>(
              value: _announcementCategory,
              decoration: const InputDecoration(
                labelText: 'Announcement category',
              ),
              items: const [
                'GENERAL NOTICE',
                'PROGRAMME NEWS',
                'OPPORTUNITY NOTICE',
                'ORGANISATIONAL UPDATE',
                'SCHEDULE CHANGE',
              ].map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _announcementCategory = value);
                      }
                    },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _createAnnouncement,
                icon: const Icon(Icons.campaign_outlined),
                label: const Text('Publish announcement'),
              ),
            ),
            const SizedBox(height: 24),
            _opportunityManagementSection(),
            _talentManagementSection(),
            _programmeManagementSection(),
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
                                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                  stream: AppServices.users.doc(application.id).snapshots(),
                                  builder: (context, memberSnapshot) {
                                    final member = memberSnapshot.data?.data() ?? {};
                                    final displayName = member['displayName'] is String &&
                                            (member['displayName'] as String).trim().isNotEmpty
                                        ? (member['displayName'] as String).trim()
                                        : 'TACIA member';
                                    final email = member['email'] is String
                                        ? (member['email'] as String).trim()
                                        : '';
                                    final location = member['location'] is String
                                        ? (member['location'] as String).trim()
                                        : '';
                                    final initial = displayName == 'TACIA member'
                                        ? 'T'
                                        : displayName.substring(0, 1).toUpperCase();

                                    return ListTile(
                                      dense: true,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: Brand.deepPurple,
                                        child: Text(
                                          initial,
                                          style: const TextStyle(
                                            color: Brand.purpleBright,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Brand.text,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            status.replaceAll('_', ' ').toUpperCase(),
                                            style: const TextStyle(
                                              color: Brand.purpleBright,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          if (email.isNotEmpty)
                                            Text(
                                              email,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          if (location.isNotEmpty)
                                            Text(
                                              location,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          if (memberSnapshot.hasError)
                                            const Text('Member details unavailable'),
                                        ],
                                      ),
                                      trailing: PopupMenuButton<String>(
                                        tooltip: 'Update application status',
                                        onSelected: (value) => _reviewApplication(
                                          opportunity.id,
                                          application.id,
                                          value,
                                        ),
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: 'under_review',
                                            child: Text('Under review'),
                                          ),
                                          PopupMenuItem(
                                            value: 'accepted',
                                            child: Text('Accept'),
                                          ),
                                          PopupMenuItem(
                                            value: 'declined',
                                            child: Text('Decline'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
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
