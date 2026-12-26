import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../join/join_tacia_screen.dart';
import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../../core/secure_storage_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  final _location = TextEditingController();
  final _headline = TextEditingController();
  final _categories = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  bool _uploading = false;
  String? _photoPath;
  String? _savedPhotoPath;
  String? _unsavedPhotoPath;

  void _hydrate(Map<String, dynamic> profile, Map<String, dynamic> talent) {
    if (_loaded) return;
    _name.text = _string(profile['displayName']);
    _bio.text = _string(talent['bio']).isNotEmpty ? _string(talent['bio']) : _string(profile['bio']);
    _location.text = _string(talent['location']).isNotEmpty ? _string(talent['location']) : _string(profile['location']);
    _headline.text = _string(talent['headline']);
    final rawCategories = talent['categories'];
    _categories.text = rawCategories is List ? rawCategories.whereType<String>().join(', ') : '';
    final talentPhoto = talent['photoPath'];
    final profilePhoto = profile['photoPath'];
    _photoPath = talentPhoto is String ? talentPhoto : profilePhoto is String ? profilePhoto : null;
    _savedPhotoPath = _photoPath;
    _loaded = true;
  }

  Future<void> _save() async {
    if (_saving || _name.text.trim().length < 2) {
      _showMessage('Enter your full name before saving.');
      return;
    }
    if (_name.text.trim().length > 100 ||
        _bio.text.trim().length > 1500 ||
        _location.text.trim().length > 120 ||
        _headline.text.trim().length > 120) {
      _showMessage('Some profile fields exceed their allowed length. Shorten the text and try again.');
      return;
    }
    final cats = _categories.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
    if (cats.length > 20 || cats.any((value) => value.length > 60)) {
      _showMessage('Add up to 20 talent categories. Each category must be 60 characters or fewer.');
      return;
    }

    final user = AppServices.auth.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      // Preserve an administrator-hidden talent profile when the member
      // edits their details. A normal profile save must not override moderation.
      final existingTalent = await AppServices.talents.doc(user.uid).get();
      final existingStatus = existingTalent.data()?['status'];
      final talentStatus =
          existingStatus == 'hidden' ? 'hidden' : 'published';

      final batch = AppServices.db.batch();
      batch.set(AppServices.users.doc(user.uid), {
        'displayName': _name.text.trim(),
        'bio': _bio.text.trim(),
        'location': _location.text.trim(),
        'photoPath': _photoPath,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      batch.set(AppServices.talents.doc(user.uid), {
        'uid': user.uid,
        'displayName': _name.text.trim(),
        'bio': _bio.text.trim(),
        'headline': _headline.text.trim(),
        'location': _location.text.trim(),
        'categories': cats,
        'photoPath': _photoPath,
        'updatedAt': FieldValue.serverTimestamp(),
        'status': talentStatus,
      }, SetOptions(merge: true));
      await batch.commit();
      final oldPath = _savedPhotoPath;
      final newPath = _photoPath;
      if (oldPath != null && oldPath != newPath) {
        try {
          await AppServices.storage.ref(oldPath).delete();
        } on FirebaseException {
          // A stale image can be cleaned up later; do not fail a saved profile.
        }
      }
      _savedPhotoPath = newPath;
      _unsavedPhotoPath = null;
      if (mounted) {
        _showMessage(talentStatus == 'hidden'
            ? 'Your profile has been saved. It remains hidden from Explore.'
            : 'Your talent profile has been saved and published.');
      }
    } on FirebaseException catch (error) {
      if (mounted) _showMessage(_friendlyFirebaseError(error));
    } catch (_) {
      if (mounted) _showMessage('Your profile could not be saved. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickPhoto() async {
    if (_uploading) return;
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1200, maxHeight: 1200);
      if (picked == null || !mounted) return;
      final user = AppServices.auth.currentUser;
      if (user == null) return;
      setState(() => _uploading = true);
      final path = await AppServices.uploadProfileImage(File(picked.path), user.uid);
      final previousUnsavedPath = _unsavedPhotoPath;
      if (previousUnsavedPath != null && previousUnsavedPath != path) {
        try {
          await AppServices.storage.ref(previousUnsavedPath).delete();
        } on FirebaseException {
          // Leave cleanup to the storage retention process if deletion fails.
        }
      }
      if (mounted) {
        setState(() {
          _photoPath = path;
          _unsavedPhotoPath = path;
        });
        _showMessage('Photo uploaded. Save your profile to publish the change.');
      }
    } on FirebaseException catch (error) {
      if (mounted) _showMessage(_friendlyFirebaseError(error));
    } catch (_) {
      if (mounted) _showMessage('The photo could not be uploaded. Please try another image.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  String _friendlyFirebaseError(FirebaseException error) {
    if (error.code == 'permission-denied') return 'This action is not permitted by the current Firebase security rules.';
    if (error.code == 'unavailable') return 'Firebase is temporarily unavailable. Check your connection.';
    if (error.code == 'unauthenticated') return 'Your session has expired. Sign in again.';
    return 'The request could not be completed. Please try again.';
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _location.dispose();
    _headline.dispose();
    _categories.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AppServices.auth.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in to view your profile.')));
    return Scaffold(
      appBar: AppBar(
        title: const Text('My profile', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(tooltip: 'My applications', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyTaciaApplicationsScreen())), icon: const Icon(Icons.assignment_outlined)),
          IconButton(tooltip: 'Sign out', onPressed: () => AppServices.auth.signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: AppServices.users.doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Your profile could not be loaded.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final profile = snapshot.data!.data() ?? <String, dynamic>{};
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: AppServices.talents.doc(user.uid).snapshots(),
            builder: (context, talentSnapshot) {
              if (talentSnapshot.hasError) return const Center(child: Text('Your talent profile could not be loaded.'));
              if (!talentSnapshot.hasData) return const Center(child: CircularProgressIndicator());
              _hydrate(profile, talentSnapshot.data!.data() ?? <String, dynamic>{});
              final talentData = talentSnapshot.data!.data() ?? <String, dynamic>{};
              final isPublished = talentData['status'] == 'published';

              return ListView(
                padding: const EdgeInsets.fromLTRB(17, 15, 17, 35),
                children: [
                  Container(
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: const Color(0xFF100D19),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Brand.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'YOUR TACIA IDENTITY',
                                style: TextStyle(
                                  color: Brand.purpleBright,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isPublished
                                    ? const Color(0xFF193126)
                                    : Brand.surfaceRaised,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isPublished
                                      ? const Color(0xFF315C46)
                                      : Brand.border,
                                ),
                              ),
                              child: Text(
                                isPublished ? 'PUBLISHED' : 'NOT PUBLISHED',
                                style: TextStyle(
                                  color: isPublished
                                      ? const Color(0xFF91D8AC)
                                      : Brand.muted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _uploading ? null : _pickPhoto,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Brand.purpleBright,
                                width: 1.5,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 43,
                              backgroundColor: Brand.surfaceRaised,
                              child: _uploading
                                  ? const CircularProgressIndicator()
                                  : _photoPath == null
                                      ? const Icon(
                                          Icons.add_a_photo_outlined,
                                          color: Brand.purpleBright,
                                          size: 27,
                                        )
                                      : ClipOval(
                                          child: SecureStorageImage(
                                            path: _photoPath,
                                            width: 86,
                                            height: 86,
                                            placeholder: const Icon(
                                              Icons.person_outline,
                                              color: Brand.purple,
                                              size: 30,
                                            ),
                                          ),
                                        ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        ListenableBuilder(
                          listenable: Listenable.merge([_name, _headline]),
                          builder: (context, child) {
                            return Column(
                              children: [
                                Text(
                                  _name.text.trim().isEmpty
                                      ? 'Your name'
                                      : _name.text.trim(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Brand.text,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _headline.text.trim().isEmpty
                                      ? 'Build your professional talent identity'
                                      : _headline.text.trim(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Brand.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Tap your photograph to change it',
                          style: TextStyle(
                            color: Brand.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const _ProfileSectionHeading(
                    title: 'PERSONAL INFORMATION',
                    subtitle: 'How other TACIA members identify you.',
                  ),
                  const SizedBox(height: 13),
                  _field(_name, 'Full name'),
                  _field(_location, 'City, country'),
                  const SizedBox(height: 12),
                  const _ProfileSectionHeading(
                    title: 'YOUR TALENT PROFILE',
                    subtitle: 'Show the community what you do and what you offer.',
                  ),
                  const SizedBox(height: 13),
                  _field(
                    _headline,
                    'Professional headline',
                  ),
                  Builder(
                    builder: (context) {
                      const options = [
                        'Creative Arts',
                        'Intellectual Development',
                        'Sports',
                        'Science & Innovation',
                        'Mentorship',
                        'Capacity Building',
                        'Talent Development',
                        'Community Development',
                      ];

                      final selected = _categories.text
                          .split(',')
                          .map((value) => value.trim())
                          .where((value) => value.isNotEmpty)
                          .toSet();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SELECT YOUR TALENT AREAS',
                            style: TextStyle(
                              color: Brand.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 3,
                            children: options.map((category) {
                              final isSelected = selected.contains(category);

                              return ChoiceChip(
                                label: Text(category),
                                selected: isSelected,
                                onSelected: (value) {
                                  setState(() {
                                    if (value) {
                                      selected.add(category);
                                    } else {
                                      selected.remove(category);
                                    }
                                    _categories.text =
                                        selected.join(', ');
                                  });
                                },
                                selectedColor: Brand.deepPurple,
                                backgroundColor: Brand.surface,
                                side: BorderSide(
                                  color: isSelected
                                      ? Brand.purpleBright
                                      : Brand.border,
                                ),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Brand.text
                                      : Brand.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                showCheckmark: true,
                                checkmarkColor: Brand.text,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _categories,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Your categories',
                              hintText: 'Add custom categories separated by commas',
                              helperText: 'You can select areas above or type your own.',
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                      );
                    },
                  ),
                  _field(_bio, 'About your talent', lines: 4),
              const SizedBox(height: 14),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _saving || _uploading ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save and publish talent profile'),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your published profile can be discovered by signed-in TACIA members. Share only information you are comfortable making visible to the member community.',
                style: TextStyle(color: Brand.muted, fontSize: 11, height: 1.5),
              ),
            ],
          );
            },
          );
        },
      ),
    );
  }
}

String _string(dynamic value) => value is String ? value : '';

Widget _field(TextEditingController controller, String label, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        minLines: lines,
        maxLines: lines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label),
      ),
    );


class _ProfileSectionHeading extends StatelessWidget {
  const _ProfileSectionHeading({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Brand.purpleBright,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: Brand.muted,
            fontSize: 11,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
