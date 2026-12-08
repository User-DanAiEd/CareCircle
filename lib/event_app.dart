import 'package:flutter/material.dart';
import 'd/pages/main_event_hub.dart';

class CareCircleEventApp extends StatelessWidget {
  final bool embedded;
  const CareCircleEventApp({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return const EventHomeScreen();
    }
    return const MaterialApp(
      title: 'CareCircle • Events',
      debugShowCheckedModeBanner: false,
      home: EventHomeScreen(),
    );
  }
}
