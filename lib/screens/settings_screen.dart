import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart'; // import darkModeNotifier

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  // Update dark mode globally + save in SharedPreferences
  Future<void> _updateDarkMode(bool value) async {
    darkModeNotifier.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  // Reset password using Firebase
  Future<void> _resetPassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Password reset link sent to ${user.email}")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Failed to send reset email: $e")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No user email found")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        children: [
          // Notifications toggle (can later be linked to Firebase or Local Notifications)
          SwitchListTile(
            title: const Text("Enable Notifications"),
            value: _notificationsEnabled,
            onChanged: (val) {
              setState(() => _notificationsEnabled = val);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(val
                      ? "✅ Notifications enabled"
                      : "🔕 Notifications disabled"),
                ),
              );
            },
            secondary: const Icon(Icons.notifications),
          ),

          // Dark Mode toggle (syncs with global theme)
          ValueListenableBuilder(
            valueListenable: darkModeNotifier,
            builder: (context, isDarkMode, _) {
              return SwitchListTile(
                title: const Text("Dark Mode"),
                value: isDarkMode,
                onChanged: (val) => _updateDarkMode(val),
                secondary: const Icon(Icons.dark_mode),
              );
            },
          ),

          // Change password (via Firebase)
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Change Password"),
            onTap: _resetPassword,
          ),

          // App info
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("App Info"),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "MoodMuse",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2025 MoodMuse Inc.",
              );
            },
          ),
        ],
      ),
    );
  }
}
