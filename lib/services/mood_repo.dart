import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mood_checkin_model.dart';

class MoodRepo {
  final _db = FirebaseFirestore.instance;

  Future<void> addCheckin(MoodCheckin checkin, String uid) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('mood_checkins')
        .add(checkin.toMap());
  }

  Stream<List<MoodCheckin>> getCheckins(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('mood_checkins')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
        snap.docs.map((doc) => MoodCheckin.fromDoc(doc)).toList());
  }
}
