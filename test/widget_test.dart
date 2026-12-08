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
}
