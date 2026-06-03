import 'package:flutter/material.dart';
import 'screens/daily_page_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const GalpiApp());
}

class GalpiApp extends StatelessWidget {
  const GalpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '갈피',
      theme: galpiTheme(),
      debugShowCheckedModeBanner: false,
      home: DailyPageScreen(date: DateTime.now()),
    );
  }
}
