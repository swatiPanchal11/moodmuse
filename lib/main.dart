import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moodmuse/services/firestore_service.dart';
import 'screens/sign_in_screen.dart';
import 'home_dashboard.dart';
import 'screens/splash_screen.dart';
import 'screens/agreement_screen.dart';
import 'firebase_options.dart';
import 'screens/settings_screen.dart';

// Global notifier for theme
ValueNotifier<bool> darkModeNotifier = ValueNotifier(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch async errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Load dark mode preference before running app
    final prefs = await SharedPreferences.getInstance();
    final isDarkMode = prefs.getBool('isDarkMode') ?? false;
    darkModeNotifier.value = isDarkMode;

    runApp(const MoodMuseApp());
  } catch (e, stack) {
    // This will log any Firebase init issues
    debugPrint("🔥 Firebase init error: $e");
    debugPrintStack(stackTrace: stack);
  }
}

class MoodMuseApp extends StatelessWidget {
  const MoodMuseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDarkMode, _) {
        return MaterialApp(
          title: 'MoodMuse',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.indigo,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.indigo,
            brightness: Brightness.dark,
          ),
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: SplashScreenWrapper(),
        );
      },
    );
  }
}

class SplashScreenWrapper extends StatefulWidget {
  @override
  _SplashScreenWrapperState createState() => _SplashScreenWrapperState();
}

class _SplashScreenWrapperState extends State<SplashScreenWrapper> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), checkAgreementStatus);
  }

  void checkAgreementStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool accepted = prefs.getBool('agreementAccepted') ?? false;

    if (!accepted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AgreementScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AuthGate()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen(); // simple logo + welcome screen
  }
}

class AuthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return HomeDashboard();
        } else {
          return SignInScreen();
        }
      },
    );
  }
}
