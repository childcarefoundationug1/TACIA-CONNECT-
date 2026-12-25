import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
        'status': 'published',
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
      if (mounted) _showMessage('Your talent profile has been saved and published.');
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
        actions: [IconButton(tooltip: 'Sign out', onPressed: () => AppServices.auth.signOut(), icon: const Icon(Icons.logout))],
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
              return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _uploading ? null : _pickPhoto,
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: const Color(0xFFEDE5F7),
                        child: _uploading
                            ? const CircularProgressIndicator()
                            : _photoPath == null
                                ? const Icon(Icons.add_a_photo_outlined, color: Brand.purple, size: 28)
                                : ClipOval(
                                    child: SecureStorageImage(
                                      path: _photoPath,
                                      width: 92,
                                      height: 92,
                                      placeholder: const Icon(Icons.person_outline, color: Brand.purple, size: 30),
                                    ),
                                  ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Tap to add a profile photograph', style: TextStyle(color: Brand.muted, fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _field(_name, 'Full name'),
              _field(_headline, 'Talent headline (e.g. Dancer and choreographer)'),
              _field(_categories, 'Talent categories (comma separated)'),
              _field(_location, 'City, country'),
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
