import 'package:flutter/material.dart';
import 'theme.dart';
import 'session.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.load();
  runApp(const BulusApp());
}

class BulusApp extends StatelessWidget {
  const BulusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buluş',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
