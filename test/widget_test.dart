import 'package:flutter_test/flutter_test.dart';

import 'package:e_ride_assist/main.dart';
import 'package:e_ride_assist/screens/screen_two.dart';

void main() {
  testWidgets('App starts on splash and navigates to screen two', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(ScreenTwo), findsOneWidget);
    expect(find.text('Find Charging Station'), findsOneWidget);
  });
}

