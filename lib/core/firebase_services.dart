import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AppServices {
  AppServices._();

  static final auth = FirebaseAuth.instance;
  static final db = FirebaseFirestore.instance;
  static final storage = FirebaseStorage.instance;

  static CollectionReference<Map<String, dynamic>> get users => db.collection('users');
  static CollectionReference<Map<String, dynamic>> get talents => db.collection('talents');
  static CollectionReference<Map<String, dynamic>> get events => db.collection('events');
  static CollectionReference<Map<String, dynamic>> get opportunities => db.collection('opportunities');
  static CollectionReference<Map<String, dynamic>> get announcements => db.collection('announcements');
  static CollectionReference<Map<String, dynamic>> get posts => db.collection('community_posts');
  static CollectionReference<Map<String, dynamic>> get programmes => db.collection('programmes');

  /// Creates the private member document exactly once, even if the auth gate
  /// and registration flow reach this method at nearly the same time.
  static Future<void> ensureProfile(User user, {String? name}) async {
    final ref = users.doc(user.uid);
    await db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final suppliedName = (name ?? user.displayName ?? '').trim();
      if (snapshot.exists) {
        final existingName = snapshot.data()?['displayName'];
        if (suppliedName.isNotEmpty && (existingName is! String || existingName.trim().isEmpty)) {
          transaction.update(ref, {
            'displayName': suppliedName,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        return;
      }
      transaction.set(ref, {
        'uid': user.uid,
        'displayName': suppliedName,
        'email': user.email ?? '',
        'photoPath': null,
        'bio': '',
        'talentCategories': <String>[],
        'location': '',
        'role': 'member',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  static Future<String> uploadProfileImage(File file, String uid) async {
    final ref = storage.ref('profile_images/$uid/avatar_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.fullPath;
  }

  static Future<bool> isAdministrator() async {
    final user = auth.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult();
    return token.claims?['admin'] == true;
  }
}
