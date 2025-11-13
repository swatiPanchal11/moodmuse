import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter/services.dart';
import '../../services/firestore_service.dart';

class MoodCalendarScreen extends StatefulWidget {
  const MoodCalendarScreen({Key? key}) : super(key: key);

  @override
  State<MoodCalendarScreen> createState() => _MoodCalendarScreenState();
}

class _MoodCalendarScreenState extends State<MoodCalendarScreen> {
  late final String _userId;
  Map<DateTime, List<Map<String, dynamic>>> _entriesByDate = {};
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _userId = FirebaseAuth.instance.currentUser!.uid;
    _loadEntries();
  }

  void _loadEntries() async {
    final entries = await FirestoreService().getMoodEntries(_userId);

    final Map<DateTime, List<Map<String, dynamic>>> groupedEntries = {};

    for (var entry in entries) {
      DateTime date = DateTime.parse(entry['timestamp']).toLocal();
      DateTime justDate = DateTime(date.year, date.month, date.day);
      if (groupedEntries[justDate] == null) {
        groupedEntries[justDate] = [];
      }
      groupedEntries[justDate]!.add(entry);
    }

    setState(() {
      _entriesByDate = groupedEntries;
    });
  }

  List<Map<String, dynamic>> _getEntriesForDay(DateTime day) {
    return _entriesByDate[DateTime(day.year, day.month, day.day)] ?? [];
  }

  Color _getColorForMood(String mood) {
    switch (mood) {
      case 'Happy':
        return Colors.yellow;
      case 'Sad':
        return Colors.blue;
      case 'Angry':
        return Colors.red;
      case 'Excited':
        return Colors.orange;
      case 'Tired':
        return Colors.grey;
      case 'Bored':
        return Colors.purple;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Calendar')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2023, 1, 1),
            lastDay: DateTime(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              final entries = _getEntriesForDay(selectedDay);
              if (entries.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MoodEntryDetailScreen(
                        date: selectedDay, entries: entries),
                  ),
                );
              }
            },
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final entries = _getEntriesForDay(day);
                if (entries.isNotEmpty) {
                  return Container(
                    margin: const EdgeInsets.all(6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _getColorForMood(entries.last['mood'])
                          .withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${day.day}'),
                  );
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MoodEntryDetailScreen extends StatelessWidget {
  final DateTime date;
  final List<Map<String, dynamic>> entries;

  const MoodEntryDetailScreen(
      {required this.date, required this.entries, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${date.year}-${date.month}-${date.day}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return Card(
            child: ListTile(
              title: Text(entry['note']),
              subtitle: Text(entry['mood']),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: entry['note']));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied to clipboard!')),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
