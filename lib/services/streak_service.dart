import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StreakService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<int> getStreak() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    try {
      final doc = await _firestore.collection('streaks').doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        // Firestore stores numbers as int/double — cast carefully
        final streak = doc.data()!['streak'];
        return (streak is int) ? streak : (streak as num).toInt();
      } else {
        return 0;
      }
    } catch (e) {
      print('❌ Error getting streak: $e');
      return 0;
    }
  }

  Future<void> updateStreak() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    if (!doc.exists) {
      await docRef.set({
        'streak': 1,
        'lastCheckin': todayDate.toIso8601String(),
      });
      return;
    }

    final data = doc.data()!;
    final lastCheckin = DateTime.parse(data['lastCheckin']);
    final lastDate = DateTime(lastCheckin.year, lastCheckin.month, lastCheckin.day);

    int streak = data['streak'];

    if (todayDate.difference(lastDate).inDays == 1) {
      streak += 1; // continue streak
    } else if (todayDate.difference(lastDate).inDays > 1) {
      streak = 1; // reset streak
    }

    await docRef.update({
      'streak': streak,
      'lastCheckin': todayDate.toIso8601String(),
    });
  }

}
