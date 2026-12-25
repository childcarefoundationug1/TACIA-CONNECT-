import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  Future<void> _apply(String opportunityId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) return;

    final application = AppServices.opportunities
        .doc(opportunityId)
        .collection('applications')
        .doc(user.uid);

    try {
      final submitted = await AppServices.db.runTransaction<bool>(
        (transaction) async {
          final existing = await transaction.get(application);
          if (existing.exists) return false;

          transaction.set(application, {
            'uid': user.uid,
            'status': 'submitted',
            'createdAt': FieldValue.serverTimestamp(),
          });

          return true;
        },
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              submitted
                  ? 'Your application has been submitted.'
                  : 'You have already applied for this opportunity.',
            ),
          ),
        );
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.code == 'permission-denied'
                  ? 'Applications are not open for this opportunity.'
                  : 'Your application could not be submitted. Try again.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _withdraw(String opportunityId, BuildContext context) async {
    final user = AppServices.auth.currentUser;
    if (user == null) return;

    try {
      await AppServices.opportunities
          .doc(opportunityId)
          .collection('applications')
          .doc(user.uid)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your application has been withdrawn.'),
          ),
        );
      }
    } on FirebaseException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your application could not be withdrawn.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Opportunities',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: AppServices.opportunities
            .where('status', isEqualTo: 'published')
            .limit(60)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _OpportunityMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Unable to load opportunities',
              message: 'Please check your connection and try again.',
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final documents = snapshot.data!.docs;

          if (documents.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                _OpportunitiesIntroduction(),
                SizedBox(height: 50),
                _OpportunityMessage(
                  icon: Icons.explore_outlined,
                  title: 'New opportunities are on the way',
                  message:
                      'Mentorship, training, career guidance, competitions '
                      'and collaboration opportunities published by TACIA '
                      'will appear here.',
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              const _OpportunitiesIntroduction(),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'AVAILABLE OPPORTUNITIES',
                      style: TextStyle(
                        color: Brand.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  Text(
                    '${documents.length} available',
                    style: const TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              ...documents.map((document) {
                final data = document.data();
                final category = _string(data['category']).isEmpty
                    ? 'OPPORTUNITY'
                    : _string(data['category']);
                final title = _string(data['title']).isEmpty
                    ? 'Opportunity'
                    : _string(data['title']);
                final description = _string(data['description']);
                final deadline = _string(data['deadline']);
                final user = AppServices.auth.currentUser;

                return _OpportunityCard(
                  category: category,
                  title: title,
                  description: description,
                  deadline: deadline,
                  applicationStream: user == null
                      ? null
                      : AppServices.opportunities
                          .doc(document.id)
                          .collection('applications')
                          .doc(user.uid)
                          .snapshots(),
                  onApply: () => _apply(document.id, context),
                  onWithdraw: () => _withdraw(document.id, context),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _OpportunitiesIntroduction extends StatelessWidget {
  const _OpportunitiesIntroduction();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF100D19),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Brand.deepPurple,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.rocket_launch_outlined,
              color: Brand.purpleBright,
              size: 23,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'YOUR NEXT OPPORTUNITY STARTS HERE',
            style: TextStyle(
              color: Brand.purpleBright,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover. Develop. Rise.',
            style: TextStyle(
              color: Brand.text,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Find opportunities to develop your talent, gain experience, '
            'connect with mentors and take your next step.',
            style: TextStyle(
              color: Brand.muted,
              height: 1.55,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({
    required this.category,
    required this.title,
    required this.description,
    required this.deadline,
    required this.applicationStream,
    required this.onApply,
    required this.onWithdraw,
  });

  final String category;
  final String title;
  final String description;
  final String deadline;
  final Stream<DocumentSnapshot<Map<String, dynamic>>>? applicationStream;
  final VoidCallback onApply;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _categoryIcon(category),
                color: Brand.purpleBright,
                size: 17,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_outward_rounded,
                color: Brand.muted,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              color: Brand.text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(
              color: Brand.muted,
              fontSize: 13,
              height: 1.55,
            ),
          ),
          if (deadline.isNotEmpty) ...[
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: Brand.backgroundRaised,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Brand.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: Brand.purpleBright,
                    size: 17,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Application deadline: $deadline',
                      style: const TextStyle(
                        color: Brand.text,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (applicationStream != null) ...[
            const SizedBox(height: 15),
            const Divider(color: Brand.border, height: 1),
            const SizedBox(height: 12),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: applicationStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Application status is temporarily unavailable.',
                    style: TextStyle(color: Brand.muted, fontSize: 11),
                  );
                }

                if (!snapshot.hasData) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                final application = snapshot.data!;
                if (!application.exists) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: onApply,
                      icon: const Icon(Icons.send_outlined, size: 17),
                      label: const Text('Apply now'),
                    ),
                  );
                }

                final status = _string(
                  application.data()?['status'],
                ).isEmpty
                    ? 'submitted'
                    : _string(application.data()?['status']);

                return Row(
                  children: [
                    Expanded(child: _ApplicationStatus(status: status)),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onWithdraw,
                      child: const Text('Withdraw'),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ApplicationStatus extends StatelessWidget {
  const _ApplicationStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'under_review' => 'UNDER REVIEW',
      'accepted' => 'ACCEPTED',
      'declined' => 'DECLINED',
      'submitted' => 'SUBMITTED',
      _ => status.replaceAll('_', ' ').toUpperCase(),
    };

    final icon = switch (status) {
      'under_review' => Icons.hourglass_top_rounded,
      'accepted' => Icons.check_circle_outline,
      'declined' => Icons.cancel_outlined,
      _ => Icons.mark_email_read_outlined,
    };

    final color = switch (status) {
      'accepted' => const Color(0xFF8FD9A8),
      'declined' => Brand.red,
      _ => Brand.purpleBright,
    };

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _OpportunityMessage extends StatelessWidget {
  const _OpportunityMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Brand.purpleBright, size: 38),
          const SizedBox(height: 15),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Brand.text,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Brand.muted,
              height: 1.55,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _categoryIcon(String category) {
  final value = category.toLowerCase();

  if (value.contains('mentor') || value.contains('guidance')) {
    return Icons.support_agent_outlined;
  }
  if (value.contains('train') || value.contains('capacity')) {
    return Icons.school_outlined;
  }
  if (value.contains('competition') || value.contains('sport')) {
    return Icons.emoji_events_outlined;
  }
  if (value.contains('volunteer') || value.contains('community')) {
    return Icons.groups_outlined;
  }
  if (value.contains('collaborat') || value.contains('partner')) {
    return Icons.handshake_outlined;
  }
  if (value.contains('career')) {
    return Icons.work_outline_rounded;
  }

  return Icons.stars_outlined;
}

String _string(dynamic value) => value is String ? value : '';
