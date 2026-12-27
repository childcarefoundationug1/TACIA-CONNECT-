import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../../core/secure_storage_image.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _controller = TextEditingController();
  final Map<String, Future<DocumentSnapshot<Map<String, dynamic>>>>
      _profileRequests = {};

  bool _sending = false;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _feedStream;

  @override
  void initState() {
    super.initState();
    _feedStream = _createFeedStream();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _createFeedStream() {
    return AppServices.posts
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .limit(60)
        .snapshots();
  }

  void _retryFeed() {
    setState(() {
      _profileRequests.clear();
      _feedStream = _createFeedStream();
    });
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _profileFor(String uid) {
    return _profileRequests.putIfAbsent(
      uid,
      () => AppServices.users.doc(uid).get(),
    );
  }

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
      final profileName = profile.data()?['displayName'];

      final candidateName = profileName is String &&
              profileName.trim().isNotEmpty
          ? profileName.trim()
          : user.displayName?.trim();

      final resolvedName = candidateName == null || candidateName.isEmpty
          ? 'TACIA member'
          : candidateName;

      final displayName = resolvedName.length > 100
          ? resolvedName.substring(0, 100)
          : resolvedName;

      await AppServices.posts.add({
        'uid': user.uid,
        'displayName': displayName,
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'published',
      });

      _controller.clear();

      if (mounted) {
        _showMessage('Your update has been published.');
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _showMessage(
          error.code == 'permission-denied'
              ? 'You are not currently allowed to publish this update.'
              : 'Your update could not be published. Check your connection and try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Your update could not be published. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _deletePost(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Brand.surface,
        title: const Text(
          'Delete this update?',
          style: TextStyle(color: Brand.text),
        ),
        content: const Text(
          'This community update will be permanently deleted.',
          style: TextStyle(color: Brand.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AppServices.posts.doc(id).delete();

      if (mounted) {
        _showMessage('Your update has been deleted.');
      }
    } on FirebaseException {
      if (mounted) {
        _showMessage('This update could not be removed.');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TACIA community',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          _buildCommunityHeader(),
          _buildComposer(),
          Expanded(child: _buildFeed()),
        ],
      ),
    );
  }

  Widget _buildCommunityHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      padding: const EdgeInsets.all(16),
      decoration: Brand.glassDecoration(
        radius: 17,
        prominent: true,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Brand.deepPurple,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Brand.border),
            ),
            child: const Icon(
              Icons.groups_2_outlined,
              color: Brand.purpleBright,
              size: 24,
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
                  'Your community. Your voice.',
                  style: TextStyle(
                    color: Brand.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Share achievements, ideas and talent updates.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
      decoration: Brand.glassDecoration(
        radius: 16,
        prominent: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.edit_note,
                color: Brand.purpleBright,
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'Share with the community',
                style: TextStyle(
                  color: Brand.text,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _controller,
            minLines: 2,
            maxLines: 4,
            maxLength: 3000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What would you like to share?',
              border: InputBorder.none,
              filled: false,
              counterStyle: TextStyle(
                color: Brand.muted,
                fontSize: 10,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _sending ? null : _publish,
              icon: _sending
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined, size: 16),
              label: Text(_sending ? 'Publishing...' : 'Publish update'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _feedStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildFeedMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Updates could not be loaded',
            message: 'Check your internet connection and try again.',
            action: TextButton.icon(
              onPressed: _retryFeed,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: Brand.purpleBright,
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        if (documents.isEmpty) {
          return _buildFeedMessage(
            icon: Icons.forum_outlined,
            title: 'The conversation starts here',
            message:
                'Be the first to share an achievement, idea or update with the TACIA community.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 20),
          itemCount: documents.length,
          itemBuilder: (context, index) {
            final document = documents[index];
            final data = document.data();

            final uid = data['uid'] is String ? data['uid'] as String : '';
            final name = data['displayName'] is String &&
                    (data['displayName'] as String).trim().isNotEmpty
                ? (data['displayName'] as String).trim()
                : 'TACIA member';

            final body = data['body'] is String
                ? data['body'] as String
                : '';

            final timestamp = data['createdAt'];
            final when = timestamp is Timestamp
                ? DateFormat('d MMM yyyy, HH:mm')
                    .format(timestamp.toDate())
                : 'Just now';

            final isOwner =
                uid.isNotEmpty && uid == AppServices.auth.currentUser?.uid;

            return _buildPostCard(
              id: document.id,
              uid: uid,
              displayName: name,
              body: body,
              when: when,
              isOwner: isOwner,
            );
          },
        );
      },
    );
  }

  Widget _buildPostCard({
    required String id,
    required String uid,
    required String displayName,
    required String body,
    required String when,
    required bool isOwner,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: Brand.glassDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAuthorAvatar(uid, displayName),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Brand.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      when,
                      style: const TextStyle(
                        color: Brand.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              if (isOwner)
                PopupMenuButton<String>(
                  tooltip: 'Post actions',
                  icon: const Icon(
                    Icons.more_horiz,
                    color: Brand.muted,
                  ),
                  onSelected: (value) {
                    if (value == 'delete') {
                      _deletePost(id);
                    }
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
          Text(
            body,
            style: const TextStyle(
              color: Brand.text,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorAvatar(String uid, String displayName) {
    final initial = displayName.isEmpty
        ? 'T'
        : displayName.substring(0, 1).toUpperCase();

    Widget fallback() {
      return CircleAvatar(
        radius: 21,
        backgroundColor: Brand.deepPurple,
        child: Text(
          initial,
          style: const TextStyle(
            color: Brand.purpleBright,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      );
    }

    if (uid.isEmpty) return fallback();

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _profileFor(uid),
      builder: (context, snapshot) {
        final photoPath = snapshot.data?.data()?['photoPath'];

        if (photoPath is String && photoPath.trim().isNotEmpty) {
          return Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Brand.purple,
                width: 1,
              ),
            ),
            child: ClipOval(
              child: SecureStorageImage(
                path: photoPath,
                width: 39,
                height: 39,
                placeholder: fallback(),
              ),
            ),
          );
        }

        return fallback();
      },
    );
  }

  Widget _buildFeedMessage({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Brand.deepPurple,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: Brand.border),
              ),
              child: Icon(
                icon,
                color: Brand.purpleBright,
                size: 27,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Brand.text,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
