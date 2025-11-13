import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:moodmuse/services/user_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

// Screens
import '../screens/breathing_screen.dart';
import '../screens/mood_journal_screen.dart';
import '../screens/mood_result_screen.dart';
import '../screens/sign_in_screen.dart';
import '../screens/chatbot_screen.dart';
import '../screens/mood_checkin_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/calender_screen.dart';

class HomeDashboard extends StatefulWidget {
  @override
  _HomeDashboardState createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final LocalAuthentication _localAuth = LocalAuthentication();

  int _currentIndex = 0;
  String? _lastSelectedMood;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      MoodSelectionScreenWithCallback(onMoodSelected: (mood) {
        setState(() {
          _lastSelectedMood = mood;
          _currentIndex = 3;
          _screens[3] = MoodResultScreen(mood: mood);
        });
      }),
      const BreathingScreen(),
      const MoodJournalScreenWithMood(mood: 'Journal'),
      MoodResultScreen(mood: _lastSelectedMood ?? 'Happy'),
      const ChatBotScreen(),
      const MoodCheckinScreen(),
    ];

    _authenticateUser();
  }

  Future<void> _authenticateUser() async {
    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();

      if (canCheckBiometrics && isDeviceSupported) {
        final bool didAuthenticate = await _localAuth.authenticate(
          localizedReason: 'Please verify your identity to access MoodMuse',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );

        if (!didAuthenticate) {
          _signOut();
        }
      }
    } on PlatformException catch (e) {
      debugPrint("Biometric error: $e");
    }
  }

  void _onItemTapped(int index) async {
    if (index == 5) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MoodCheckinScreen()),
      );
    } else {
      setState(() => _currentIndex = index);
    }
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(FirebaseAuth.instance.currentUser?.uid)
              .snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
            final streak = data['streak'] ?? 0;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "MoodMuse · $streak Days 🔥",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                // Calendar icon
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MoodCalendarScreen(),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          bottomLeft: Radius.circular(24),
        ),
        child: Drawer(
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildProfileHeader(),
                _drawerItem(Icons.home, "Home", () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 0);
                }),
                _drawerItem(Icons.person, "Profile", () async {
                  Navigator.pop(context);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                }),
                _drawerItem(Icons.settings, "Settings", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                }),
                _drawerItem(Icons.info_outline, "About", () {
                  Navigator.pop(context);
                  _showAboutDialog(context);
                }),
                const Divider(),
                _drawerItem(Icons.logout, "Log out", _signOut,
                    color: Colors.red),
              ],
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).bottomNavigationBarTheme.backgroundColor ??
              Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(context).unselectedWidgetColor,
          backgroundColor: Colors.transparent,
          elevation: 0,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.sentiment_satisfied), label: 'Mood'),
            BottomNavigationBarItem(
                icon: Icon(Icons.self_improvement), label: 'Breathing'),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Journal'),
            BottomNavigationBarItem(icon: Icon(Icons.insights), label: 'Result'),
            BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline), label: 'Chatbot'),
            BottomNavigationBarItem(
                icon: Icon(Icons.check_circle_outline), label: 'Check-in'),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Theme.of(context).iconTheme.color),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color ?? Theme.of(context).textTheme.bodyMedium?.color,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildProfileHeader() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const UserAccountsDrawerHeader(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.deepPurple, Colors.indigo]),
        ),
        accountName: Text("Guest"),
        accountEmail: Text("Not signed in"),
        currentAccountPicture: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
        ),
      );
    }

    final service = UserProfileService();
    return StreamBuilder<Map<String, dynamic>?>(
      stream: service.watchProfile(user.uid),
      builder: (context, snap) {
        final data = snap.data;
        final username = (data?['username'] as String?) ?? 'MoodMuse User';
        final avatarKey = (data?['avatarKey'] as String?) ?? '😀';
        final email = user.email ?? (data?['email'] as String? ?? '—');

        return UserAccountsDrawerHeader(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.deepPurple, Colors.indigo]),
          ),
          accountName: Text(username),
          accountEmail: Text(email),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(avatarKey, style: const TextStyle(fontSize: 26)),
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: "MoodMuse",
      applicationVersion: "v1.0.0",
      applicationIcon: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.deepPurpleAccent,
        ),
        child: const Icon(Icons.mood, color: Colors.white, size: 32),
      ),
      children: [
        const SizedBox(height: 12),
        const Text(
          "MoodMuse helps you track your moods, write journals, chat with AI, "
              "and practice mindfulness for better mental well-being.",
          style: TextStyle(fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 16),
        const Divider(),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.email_outlined, color: Colors.deepPurple),
          title: Text("Contact Us"),
          subtitle: Text("support@moodmuse.app"),
        ),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.web_outlined, color: Colors.deepPurple),
          title: Text("Website"),
          subtitle: Text("www.moodmuse.app"),
        ),
      ],
    );
  }
}

// --- Mood Selection Screen ---
class MoodSelectionScreenWithCallback extends StatelessWidget {
  final void Function(String) onMoodSelected;
  const MoodSelectionScreenWithCallback(
      {required this.onMoodSelected, super.key});

  @override
  Widget build(BuildContext context) {
    final moods = [
      {'emoji': '😄', 'label': 'Happy'},
      {'emoji': '😢', 'label': 'Sad'},
      {'emoji': '😐', 'label': 'Bored'},
      {'emoji': '😠', 'label': 'Angry'},
      {'emoji': '😴', 'label': 'Tired'},
      {'emoji': '🤩', 'label': 'Excited'},
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).scaffoldBackgroundColor,
            Theme.of(context).colorScheme.surface,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              Text(
                "How are you feeling today?",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  itemCount: moods.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final emoji = moods[index]['emoji'] as String;
                    final label = moods[index]['label'] as String;

                    return GestureDetector(
                      onTap: () => onMoodSelected(label),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(2, 6),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 40)),
                            const SizedBox(height: 10),
                            Text(
                              label,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
