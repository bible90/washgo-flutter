import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'landing_page.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const WashGoApp());
}

class WashGoApp extends StatelessWidget {
  const WashGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WashGo',
      theme: ThemeData(
        primarySwatch: Colors.cyan,
        scaffoldBackgroundColor: const Color(0xFFF0F8FF), // Alice Blue
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00ACC1),
          primary: const Color(0xFF00ACC1),
          secondary: const Color(0xFF00838F),
        ),
        fontFamily: 'Roboto',
      ),
      home: Builder(
        builder: (context) => LandingPage(
          onGetStarted: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginPage(),
              ),
            );
          },
        ),
      ),
    );
  }
}