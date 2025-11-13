import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

class MoodJournalScreenWithMood extends StatefulWidget {
  final String mood;

  const MoodJournalScreenWithMood({required this.mood, Key? key})
      : super(key: key);

  @override
  State<MoodJournalScreenWithMood> createState() =>
      _MoodJournalScreenWithMoodState();
}

class _MoodJournalScreenWithMoodState extends State<MoodJournalScreenWithMood> {
  final TextEditingController _controller = TextEditingController();
  late final String _userId;
  late Future<List<Map<String, dynamic>>> _moodEntriesFuture;

  @override
  void initState() {
    super.initState();
    _userId = FirebaseAuth.instance.currentUser!.uid;
    _loadMoodEntries();
  }

  void _loadMoodEntries() {
    _moodEntriesFuture = FirestoreService().getMoodEntries(_userId);
  }

  Future<void> _saveEntry() async {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    try {
      await FirestoreService().addMoodEntry(_userId, {
        'mood': widget.mood,
        'note': text,
        'timestamp': DateTime.now().toIso8601String(),
      });

      _controller.clear();
      _loadMoodEntries();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day
          .toString().padLeft(2, '0')}';
    } else if (timestamp is String) {
      return timestamp
          .split('T')
          .first;
    }
    return '';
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
          title: Text('Mood Journal: ${widget.mood}'),
        ),
        body: Padding(
        padding: const EdgeInsets.all(16.0),
    child: Column(
    children: [
    Text(
    "Write what's on your mind about feeling ${widget.mood} 🧠",
    style: const TextStyle(fontSize: 16),
    ),
    const SizedBox(height: 10),
    TextField(
    controller: _controller,
    maxLines: 3,
    decoration: const InputDecoration(
    hintText: 'Type your mood, thoughts, or anything...',
    border: OutlineInputBorder(),
    ),
    ),
    const SizedBox(height: 10),
    ElevatedButton(
    onPressed: _saveEntry,
    child: const Text('Save Entry'),
    ),
    const Divider(height: 30),
    const Text(
    'Past Entries',
    style: TextStyle(fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 10),
    Expanded(
    child: FutureBuilder<List<Map<String, dynamic>>>(
    future: _moodEntriesFuture,
    builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
    return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
    return Center(child: Text('Error: ${snapshot.error}'));
    }

    final entries = snapshot.data ?? [];

    if (entries.isEmpty) {
    return const Center(child: Text('No entries yet.'));
    }

    return ListView.builder(
    itemCount: entries.length,
    itemBuilder: (context, index) {
    final entry = entries[index];
    return Card(
    child: ListTile(
    title: Text('${entry['note']}'),
    subtitle: Text('${_formatTimestamp(
    entry['timestamp'])} [${entry['mood']}]'),
    onLongPress: () {
    showDialog(
    context: context,
    builder: (context) =>
    AlertDialog(
    title: const Text('Delete Entry'),
    content: const Text(
    'Do you want to delete this entry permanently?'),
    actions: [
    TextButton(
    onPressed: () => Navigator.pop(context),
    child: const Text('Cancel'),
    ),
    TextButton(
    onPressed: () async {
    Navigator.pop(context);
    final entryId = entry['id'];
    if (entryId != null) {
    await FirestoreService().deleteMoodEntry(entryId);
    _loadMoodEntries();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Entry deleted.')),
    );
    } else {
    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Error: Entry ID not found.')),
    );
    }
    },
    child: const Text(
    'Delete', style: TextStyle(color: Colors.red)),
    ),
    ],
    ),
    );
    },
    ),
    );
    },
    );
  }
  )
  )
  ]
  )
  )
  );
}}

