import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:e_ride_assist/main.dart';

void main() {
  testWidgets('Garage displays the stored vehicles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('My Garage'), findsOneWidget);
    expect(find.text('Nova E-Bike'), findsOneWidget);
    expect(find.text('Volt Scooter'), findsOneWidget);
    expect(find.text('Trail Rider'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  };

  testWidgets('Search filters the garage list', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('garage-search-field')), 'Trail');
    await tester.pump();

    expect(find.text('Trail Rider'), findsOneWidget);
    expect(find.text('Nova E-Bike'), findsNothing);

    await tester.tap(find.byKey(const Key('clear-search-button')));
    await tester.pump();

    expect(find.text('Nova E-Bike'), findsOneWidget);
  };

  testWidgets('A vehicle can be added to the garage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Add vehicle'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('vehicle-name-field')),
      'City Glider',
    );
    await tester.enterText(
      find.byKey(const Key('vehicle-model-field')),
      'Lightweight 250W',
    );
    await tester.enterText(
      find.byKey(const Key('vehicle-battery-field')),
      '75',
    );
    await tester.enterText(find.byKey(const Key('vehicle-range-field')), '30');
    await tester.tap(find.text('Add vehicle'));
    await tester.pumpAndSettle();

    expect(find.text('City Glider'), findsOneWidget);
    expect(find.text('Lightweight 250W'), findsOneWidget);
  };

  testWidgets('A vehicle can be removed from the garage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Remove Nova E-Bike'));
    await tester.pumpAndSettle();

    expect(find.text('Nova E-Bike'), findsNothing);
    expect(find.text('Nova E-Bike removed'), findsOneWidget);
  };
}
