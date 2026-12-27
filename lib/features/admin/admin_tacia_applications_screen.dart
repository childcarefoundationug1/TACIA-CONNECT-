import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class AdminTaciaApplicationsScreen extends StatelessWidget {
  const AdminTaciaApplicationsScreen({super.key});

  static const _statuses = <String>['under_review', 'more_information_required', 'shortlisted', 'approved', 'declined'];

  Future<void> _setStatus(
    BuildContext context,
    String id,
    String status,
  ) async {
    try {
      await AppServices.db.collection('tacia_applications').doc(id).update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewNote': '',
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application status updated.')),
        );
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.code == 'permission-denied'
                  ? 'Administrator permission is required.'
                  : 'The application could not be updated.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Review applications', style: TextStyle(fontWeight: FontWeight.w900))),
        body: FutureBuilder<bool>(
          future: AppServices.isAdministrator(),
          builder: (context, access) {
            if (!access.hasData) return const Center(child: CircularProgressIndicator());
            if (access.data != true) return const Center(child: Text('Administrator access is required.'));
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: AppServices.db.collection('tacia_applications').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Applications could not be loaded.'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.docs.isEmpty) return const Center(child: Text('No applications have been submitted yet.'));
                return ListView.separated(
                  padding: const EdgeInsets.all(15),
                  itemCount: snapshot.data!.docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data();
                    final name = data['fullName'] is String ? data['fullName'] as String : 'Applicant';
                    final type = _prettyType(data['applicationType']);
                    final status = _prettyStatus(data['status']);
                    final email = data['email'] is String ? data['email'] as String : '';
                    final phone = data['phone'] is String ? data['phone'] as String : '';
                    final location = data['location'] is String ? data['location'] as String : '';
                    final organisation = data['organisation'] is String ? data['organisation'] as String : '';
                    final experience = data['experience'] is String ? data['experience'] as String : '';
                    final motivation = data['motivation'] is String ? data['motivation'] as String : '';
                    final created = data['createdAt'];
                    final submittedDate = created is Timestamp
                        ? '${created.toDate().day}/${created.toDate().month}/${created.toDate().year}'
                        : 'Date pending';

                    return Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Brand.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.assignment_ind_outlined, color: Brand.purpleBright),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$type · Submitted $submittedDate',
                            style: const TextStyle(color: Brand.muted, fontSize: 11),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Current status: $status',
                            style: const TextStyle(
                              color: Brand.purpleBright,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'CONTACT INFORMATION',
                            style: TextStyle(
                              color: Brand.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .8,
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (email.isNotEmpty)
                            _applicationDetail(Icons.email_outlined, email),
                          if (phone.isNotEmpty)
                            _applicationDetail(Icons.phone_outlined, phone),
                          if (location.isNotEmpty)
                            _applicationDetail(Icons.location_on_outlined, location),
                          if (organisation.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'ORGANISATION',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(organisation, style: const TextStyle(fontSize: 12, height: 1.4)),
                          ],
                          if (experience.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'EXPERIENCE & QUALIFICATIONS',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(experience, style: const TextStyle(fontSize: 12, height: 1.5)),
                          ],
                          if (motivation.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'REASON FOR APPLYING',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(motivation, style: const TextStyle(fontSize: 12, height: 1.5)),
                          ],
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: data['status'] is String && _statuses.contains(data['status'])
                                ? data['status'] as String
                                : null,
                            decoration: const InputDecoration(labelText: 'Update application status'),
                            items: _statuses
                                .map((value) => DropdownMenuItem(
                                      value: value,
                                      child: Text(_prettyStatus(value)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) _setStatus(context, doc.id, value);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      );
}

String _prettyType(dynamic value) {
  if (value is! String || value.isEmpty) return 'TACIA application';
  return value == 'club' ? 'TACIA Club' : '${value[0].toUpperCase()}${value.substring(1)}';
}

String _prettyStatus(dynamic value) {
  switch (value) {
    case 'submitted': return 'Submitted';
    case 'under_review': return 'Under review';
    case 'more_information_required': return 'More information required';
    case 'shortlisted': return 'Shortlisted';
    case 'approved': return 'Approved';
    case 'declined': return 'Declined';
    default: return 'Status unavailable';
  }
}

Widget _applicationDetail(IconData icon, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Brand.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
