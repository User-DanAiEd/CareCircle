import 'package:flutter/material.dart';
import 'rating_home_page.dart';

class RatingsAndFeedback extends StatelessWidget {
  final bool embedded;
  const RatingsAndFeedback({super.key, this.embedded = false});

  ThemeData _buildTheme() {
    return ThemeData(
      primarySwatch: Colors.teal,
      scaffoldBackgroundColor: Colors.grey[100],
      fontFamily: 'Roboto',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _buildTheme();
    if (embedded) {
      return Theme(
        data: theme,
        child: RatingHomePage(),
      );
    }
    return MaterialApp(
      title: 'Ratings & Feedback Module',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: RatingHomePage(),
    );
  }
}
