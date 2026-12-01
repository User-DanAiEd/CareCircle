import 'package:flutter/material.dart';
import 'package:bait2073_assignment/a/pages/home_page.dart';
import 'package:bait2073_assignment/a/pages/settings_page.dart';

class CareCircleCommunityApp extends StatelessWidget {
  final bool embedded;
  const CareCircleCommunityApp({super.key, this.embedded = false});

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.light,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: Colors.teal.shade100,
        labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _buildTheme();
    if (embedded) {
      return Theme(
        data: theme,
        child: const HomePage(),
      );
    }
    return MaterialApp(
      title: 'CareCircle • Community',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const HomePage(),
      routes: {
        '/settings': (c) => const SettingsPage(),
      },
    );
  }
}
