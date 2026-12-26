import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../discover/discover_screen.dart';
import '../events/events_screen.dart';
import '../opportunities/opportunities_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _controller = TextEditingController();
  bool _sending = false;

  Future<void> _publish() async {
    final body = _controller.text.trim();
    if (_sending || body.isEmpty) return;
    if (body.length > 3000) {
      _showMessage('Your update must be 3,000 characters or fewer.');
      return;
    }
    final user = AppServices.auth.currentUser;
    if (user == null) {
      _showMessage('Sign in again to publish an update.');
      return;
    }
    setState(() => _sending = true);
    try {
      final profile = await AppServices.users.doc(user.uid).get();
      final displayName = profile.data()?['displayName'];
      await AppServices.posts.add({
        'uid': user.uid,
        'displayName': displayName is String && displayName.trim().isNotEmpty ? displayName.trim() : user.displayName ?? 'TACIA member',
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'published',
      });
      _controller.clear();
      if (mounted) _showMessage('Your update has been published.');
    } on FirebaseException catch (error) {
      if (mounted) _showMessage(error.code == 'permission-denied' ? 'You are not currently allowed to publish this update.' : 'Your update could not be published. Check your connection and try again.');
    } catch (_) {
      if (mounted) _showMessage('Your update could not be published. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _deletePost(String id) async {
    try {
      await AppServices.posts.doc(id).delete();
    } on FirebaseException {
      if (mounted) _showMessage('This update could not be removed.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('TACIA community', style: TextStyle(fontWeight: FontWeight.w900))),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 2),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Brand.backgroundRaised,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: Brand.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: Brand.deepPurple,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.groups_2_outlined,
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
                          'THE TACIA COMMUNITY',
                          style: TextStyle(
                            color: Brand.purpleBright,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Connect. Share. Grow together.',
                          style: TextStyle(
                            color: Brand.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'A space for talent, ideas and achievements.',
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/tacia/community/team_activity.jpg',
                  width: double.infinity,
                  height: 94,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            SizedBox(
              height: 112,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                children: [
                  _CommunityPathway(
                    icon: Icons.explore_outlined,
                    title: 'Discover talent',
                    subtitle: 'Meet creators',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DiscoverScreen(),
                      ),
                    ),
                  ),
                  _CommunityPathway(
                    icon: Icons.event_available_outlined,
                    title: 'Events & activities',
                    subtitle: 'Join programmes',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EventsScreen(),
                      ),
                    ),
                  ),
                  _CommunityPathway(
                    icon: Icons.lightbulb_outline,
                    title: 'Opportunities',
                    subtitle: 'Grow your talent',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OpportunitiesScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: Brand.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Brand.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.edit_note, color: Brand.purpleBright, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Share with the community',
                          style: TextStyle(
                            color: Brand.text,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 3000,
                      decoration: const InputDecoration(hintText: 'Share an achievement, idea or talent update...', border: InputBorder.none, filled: false),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(onPressed: _sending ? null : _publish, child: Text(_sending ? 'Publishing...' : 'Publish update')),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: AppServices.posts.where('status', isEqualTo: 'published').orderBy('createdAt', descending: true).limit(60).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text('Community updates could not be loaded.'));
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.data!.docs.isEmpty) return const Center(child: Text('The community feed is ready for its first update.', style: TextStyle(color: Brand.muted)));
                  final currentUid = AppServices.auth.currentUser?.uid;
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final document = snapshot.data!.docs[index];
                      final data = document.data();
                      final timestamp = data['createdAt'];
                      final when = timestamp is Timestamp ? DateFormat('d MMM, HH:mm').format(timestamp.toDate()) : 'Just now';
                      final displayName = data['displayName'] is String && (data['displayName'] as String).trim().isNotEmpty ? data['displayName'] as String : 'TACIA member';
                      final isOwner = data['uid'] == currentUid;
                      final initial = displayName.trim().isEmpty ? 'T' : displayName.trim().substring(0, 1).toUpperCase();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Brand.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: Brand.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(radius: 17, backgroundColor: Brand.surfaceRaised, child: Text(initial, style: const TextStyle(color: Brand.purple, fontWeight: FontWeight.w800))),
                                const SizedBox(width: 9),
                                Expanded(child: Text(displayName, style: const TextStyle(fontWeight: FontWeight.w800))),
                                Text(when, style: const TextStyle(color: Brand.muted, fontSize: 10)),
                                if (isOwner)
                                  PopupMenuButton<String>(
                                    tooltip: 'Post actions',
                                    onSelected: (value) {
                                      if (value == 'delete') _deletePost(document.id);
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete_outline, size: 18),
                                            SizedBox(width: 9),
                                            Text('Delete update'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 13),
                            Text(data['body'] is String ? data['body'] as String : '', style: const TextStyle(height: 1.5)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      );
}


class _CommunityPathway extends StatelessWidget {
  const _CommunityPathway({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 158,
      margin: const EdgeInsets.only(right: 9),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Brand.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Brand.purpleBright, size: 21),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Brand.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
