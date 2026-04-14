// Basic smoke test for the weather app.
// Verifies that the app launches and displays the title and search field.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/generated/l10n.dart';

void main() {
  testWidgets('App launches and shows weather screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app title is displayed.
    expect(find.text('Weather App'), findsOneWidget);

    // Verify that the search icon is present.
    expect(find.byIcon(Icons.search), findsOneWidget);

    // Verify that the menu button is present.
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('User can enter city name', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Find the text field.
    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    // Enter a city name.
    await tester.enterText(textField, 'London');
    await tester.pump();

    // Verify the text field contains the entered text.
    expect(find.text('London'), findsOneWidget);
  });
}
