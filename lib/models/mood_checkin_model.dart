import 'package:cloud_firestore/cloud_firestore.dart';

class MoodCheckin {
  final String id;
  final int moodScore; // 1 = very bad, 5 = very good
  final String? note;
  final DateTime createdAt;

  MoodCheckin({
    required this.id,
    required this.moodScore,
    this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'moodScore': moodScore,
      'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MoodCheckin.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodCheckin(
      id: doc.id,
      moodScore: data['moodScore'],
      note: data['note'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
