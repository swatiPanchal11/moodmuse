import 'package:flutter/material.dart';
import 'package:youtube_api/youtube_api.dart';
import 'package:url_launcher/url_launcher.dart';
import 'mood_journal_screen.dart';
import 'secrets.dart';

class MoodResultScreen extends StatefulWidget {
  final String mood;

  const MoodResultScreen({required this.mood, Key? key}) : super(key: key);

  @override
  State<MoodResultScreen> createState() => _MoodResultScreenState();
}

class _MoodResultScreenState extends State<MoodResultScreen> {
  final Map<String, String> moodEmojis = {
    'Happy': '😄',
    'Sad': '😢',
    'Bored': '😐',
    'Angry': '😠',
    'Tired': '😴',
    'Excited': '🤩',
  };

  final Map<String, List<String>> moodSymptoms = {
    'Happy': ['Energetic', 'Optimistic', 'Talkative'],
    'Sad': ['Lonely', 'No motivation', 'Crying often'],
    'Angry': ['Irritable', 'Frustrated', 'Aggressive thoughts'],
    'Tired': ['Low energy', 'Hard to focus', 'Yawning'],
    'Excited': ['Restless', 'Overthinking', 'Can’t sleep'],
    'Bored': ['Nothing excites me', 'Unmotivated', 'Scrolling endlessly'],
  };

  final List<String> _selectedSymptoms = [];
  List<YouTubeVideo> _videoResults = [];
  bool _isLoading = false;
  bool _showSelectedSymptoms = false; // 👈 controls visibility

  static const String _apiKey =Secrets.apiKey;

  late YoutubeAPI ytApi;

  @override
  void initState() {
    super.initState();
    ytApi = YoutubeAPI(_apiKey, maxResults: 5, type: "video");
  }

  Future<void> _fetchVideos() async {
    setState(() => _isLoading = true);

    final query = [
      widget.mood,
      ..._selectedSymptoms.take(2)
    ].join(" ") + " wellness";

    List<YouTubeVideo> results = await ytApi.search(query);

    setState(() {
      _videoResults = results;
      _isLoading = false;
    });
  }

  Future<void> _launchVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Dialog for symptoms
  void _showSymptomsDialog() {
    final symptoms = moodSymptoms[widget.mood] ?? [];
    final List<String> tempSelected = List.from(_selectedSymptoms);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Select symptoms for ${widget.mood}"),
          content: SingleChildScrollView(
            child: Column(
              children: symptoms.map((symptom) {
                return StatefulBuilder(
                  builder: (context, setStateDialog) {
                    return CheckboxListTile(
                      title: Text(symptom),
                      value: tempSelected.contains(symptom),
                      onChanged: (checked) {
                        setStateDialog(() {
                          if (checked == true) {
                            tempSelected.add(symptom);
                          } else {
                            tempSelected.remove(symptom);
                          }
                        });
                      },
                    );
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("OK"),
              onPressed: () async {
                Navigator.pop(context);
                setState(() {
                  _selectedSymptoms
                    ..clear()
                    ..addAll(tempSelected);
                  _showSelectedSymptoms = true; // 👈 now symptoms appear
                });
                await _fetchVideos();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Mood Result'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Mood emoji and title
            Text(moodEmojis[widget.mood] ?? '🙂',
                style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            Text(
              'You are feeling ${widget.mood}',
              style:
              const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Journal Button
            const Text(
              'Would you like to add a journal entry for this mood?',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.book),
              label: const Text('Add Journal Entry'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        MoodJournalScreenWithMood(mood: widget.mood),
                  ),
                );
              },
            ),

            const Divider(height: 40),

            // Change mood + symptoms button
            ElevatedButton.icon(
              icon: const Icon(Icons.mood),
              label: const Text("Change Mood & Symptoms"),
              onPressed: _showSymptomsDialog,
            ),

            const Divider(height: 20),

            // 👇 Show only after selecting
            if (_showSelectedSymptoms) ...[
              const Text("Your selected symptoms:",
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _selectedSymptoms
                    .map((s) => Chip(label: Text(s)))
                    .toList(),
              ),
            ],

            if (_isLoading) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],

            if (!_isLoading && _videoResults.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  const Text("Recommended Videos:",
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._videoResults.map((video) => ListTile(
                    leading: (video.thumbnail.medium.url != null &&
                        video.thumbnail.medium.url!.isNotEmpty)
                        ? Image.network(video.thumbnail.medium.url!,
                        width: 80, fit: BoxFit.cover)
                        : const Icon(Icons.videocam, size: 40),
                    title: Text(video.title ?? 'No title'),
                    onTap: () => _launchVideo(video.url ?? ''),
                  )),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
