import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:moodmuse/home_dashboard.dart';
import 'package:moodmuse/services/streak_service.dart';
import '../models/mood_checkin_model.dart';
import '../services/mood_repo.dart';

class MoodCheckinScreen extends StatefulWidget {
  const MoodCheckinScreen({super.key});

  @override
  State<MoodCheckinScreen> createState() => _MoodCheckinScreenState();
}

class _MoodCheckinScreenState extends State<MoodCheckinScreen> {
  int _moodScore = 3;
  final _noteController = TextEditingController();
  final _repo = MoodRepo();

  void _saveCheckin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final checkin = MoodCheckin(
      id: '',
      moodScore: _moodScore,
      note: _noteController.text,
      createdAt: DateTime.now(),
    );

    await _repo.addCheckin(checkin, user.uid);

    // 🔥 update streak after saving
    final streakService = StreakService();
    await streakService.updateStreak();

    // Pop and return updated streak to home
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mood Check-in")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("How are you feeling today?",
                style: TextStyle(fontSize: 18)),
            Slider(
              value: _moodScore.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: _moodScore.toString(),
              onChanged: (val) {
                setState(() {
                  _moodScore = val.toInt();
                });
              },
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: "Optional note",
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveCheckin,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
