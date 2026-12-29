// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bait2073_assignment/a/models/auth_state.dart';
import 'package:bait2073_assignment/d/pages/event_details_page.dart';
import 'package:bait2073_assignment/d/pages/events_page.dart' show EventsPage;
import 'package:bait2073_assignment/d/pages/main_event_hub.dart';
import 'package:bait2073_assignment/d/pages/registration_confirmation_page.dart';
import 'package:bait2073_assignment/main.dart';

void main() {
  testWidgets('CareCircleLauncherApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'carecircle_demo_mode': true});

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthState(),
        child: const CareCircleLauncherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('CareCircle'), findsOneWidget);
  });

  test('parseEventDate parses MMM d, yyyy and ISO-8601 dates', () {
    expect(parseEventDate('Mar 15, 2025'), DateTime(2025, 3, 15));
    expect(parseEventDate('Apr 05, 2025'), DateTime(2025, 4, 5));
    expect(parseEventDate('2025-03-15'), DateTime(2025, 3, 15));
  });

  testWidgets('EventsPage registration parses dates cleanly without exceptions',
      (WidgetTester tester) async {
    final logs = <String?>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      logs.add(message);
    };

    try {
      await tester.pumpWidget(
        const MaterialApp(home: EventsPage(category: 'All Events')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Join').first);
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Test User');
      await tester.enterText(fields.at(1), '123456789');
      await tester.ensureVisible(find.text('Confirm Registration'));
      await tester.tap(find.text('Confirm Registration'));
      await tester.pumpAndSettle();
    } finally {
      debugPrint = originalDebugPrint;
    }

    expect(find.byType(RegistrationConfirmationPage), findsOneWidget);
    expect(
      logs.where((m) => m != null && m.contains('Error parsing date/time')),
      isEmpty,
    );
  });

  testWidgets('EventDetailsPage populates Upcoming Events for future MMM d, yyyy dates',
      (WidgetTester tester) async {
    final registered = Event(
      title: 'Beach Cleanup Drive',
      date: 'Mar 15, 2027',
      time: '8:00 AM',
      location: 'Port Dickson',
      category: 'Environment',
      organizer: 'Green Earth',
      description: 'Cleanup',
      image: 'assets/images/beach_cleanup.jpg',
    );
    final allEvents = [
      {
        'title': 'Beach Cleanup Drive',
        'date': 'Mar 15, 2027',
        'time': '8:00 AM',
        'location': 'Port Dickson',
        'category': 'Environment',
      },
      {
        'title': 'Tree Re-planting Initiative',
        'date': 'Apr 05, 2027',
        'time': '9:00 AM',
        'location': 'Hulu Langat',
        'category': 'Environment',
      },
      {
        'title': 'Coding Workshop',
        'date': 'May 04, 2027',
        'time': '2:00 PM',
        'location': 'Cyberjaya',
        'category': 'Education',
      },
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: EventDetailsPage(event: registered, allEvents: allEvents),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), '123456789');
    await tester.ensureVisible(find.text('Confirm Registration'));
    await tester.tap(find.text('Confirm Registration'));
    await tester.pumpAndSettle();

    expect(find.byType(RegistrationConfirmationPage), findsOneWidget);
    expect(find.byType(UpcomingEventCard), findsNWidgets(2));
    expect(find.text('Tree Re-planting Initiative'), findsOneWidget);
    expect(find.text('Coding Workshop'), findsOneWidget);
  });
}
