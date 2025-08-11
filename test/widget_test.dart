import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:time_tracker/providers/time_entry_provider.dart';
import 'package:time_tracker/screens/home_screen.dart';

void main() {
  testWidgets('Home screen loads and shows initial state', (
    WidgetTester tester,
  ) async {
    // Build our app with Provider for testing
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TimeEntryProvider(),
        child: MaterialApp(home: HomeScreen()),
      ),
    );

    // Allow the widget tree to build
    await tester.pumpAndSettle();

    // Check for the presence of the HomeScreen title text
    expect(find.text('Time Tracker'), findsOneWidget);

    // Check that initially there are no time entries displayed
    expect(find.byType(ListTile), findsNothing);
  });
}
