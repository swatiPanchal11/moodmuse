import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileService {
  final _col = FirebaseFirestore.instance.collection('users');

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final doc = await _col.doc(uid).get();
    return doc.data();
  }

  Future<void> saveProfile({
    required String uid,
    required String email,
    required String username,
    required String avatarKey,
  }) async {
    await _col.doc(uid).set({
      'email': email,
      'username': username,
      'avatarKey': avatarKey, // e.g. "😀"
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return _col.doc(uid).snapshots().map((s) => s.data());
  }
}
