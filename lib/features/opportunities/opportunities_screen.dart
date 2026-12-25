import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  Future<void> _apply(String opportunityId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) return;
    final application = AppServices.opportunities.doc(opportunityId).collection('applications').doc(user.uid);
    try {
      final submitted = await AppServices.db.runTransaction<bool>((transaction) async {
        final existing = await transaction.get(application);
        if (existing.exists) return false;
        transaction.set(application, {
          'uid': user.uid,
          'status': 'submitted',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(submitted ? 'Your application has been submitted.' : 'You have already applied for this opportunity.')));
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.code == 'permission-denied' ? 'Applications are not open for this opportunity.' : 'Your application could not be submitted. Try again.')));
      }
    }
  }

  Future<void> _withdraw(String opportunityId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) return;
    try {
      await AppServices.opportunities.doc(opportunityId).collection('applications').doc(user.uid).delete();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your application has been withdrawn.')));
    } on FirebaseException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your application could not be withdrawn.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Opportunities', style: TextStyle(fontWeight: FontWeight.w900))),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AppServices.opportunities.where('status', isEqualTo: 'published').limit(60).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text('Opportunities could not be loaded.'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            if (snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Text('Mentorship, training, career guidance and collaboration opportunities published by TACIA will appear here.', textAlign: TextAlign.center, style: TextStyle(color: Brand.muted, height: 1.5)),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: snapshot.data!.docs.map((document) {
                final data = document.data();
                final category = _string(data['category']).isEmpty ? 'OPPORTUNITY' : _string(data['category']).toUpperCase();
                final title = _string(data['title']).isEmpty ? 'Opportunity' : _string(data['title']);
                final deadline = _string(data['deadline']);
                final user = AppServices.auth.currentUser;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Brand.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category, style: const TextStyle(color: Brand.red, fontSize: 10, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Brand.deepPurple)),
                      const SizedBox(height: 7),
                      Text(_string(data['description']), style: const TextStyle(color: Brand.muted, height: 1.5)),
                      if (deadline.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text('Deadline: $deadline', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                      if (user != null) ...[
                        const SizedBox(height: 10),
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: AppServices.opportunities.doc(document.id).collection('applications').doc(user.uid).snapshots(),
                          builder: (context, applicationSnapshot) {
                            final applied = applicationSnapshot.data?.exists == true;
                            return Align(
                              alignment: Alignment.centerRight,
                              child: applied
                                  ? OutlinedButton.icon(
                                      onPressed: () => _withdraw(document.id, context),
                                      icon: const Icon(Icons.check_circle_outline),
                                      label: const Text('Applied · Withdraw'),
                                    )
                                  : FilledButton.icon(
                                      onPressed: () => _apply(document.id, context),
                                      icon: const Icon(Icons.send_outlined),
                                      label: const Text('Apply'),
                                    ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      );
}

String _string(dynamic value) => value is String ? value : '';
