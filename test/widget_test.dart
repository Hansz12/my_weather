import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_weather/main.dart';

void main() {
  testWidgets('Weather app loads successfully', (WidgetTester tester) async {
    // Build WeatherApp
    await tester.pumpWidget(const WeatherApp());

    // Verify city name appears
    expect(find.text('Kuala Lumpur'), findsOneWidget);

    // Verify refresh button exists
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
