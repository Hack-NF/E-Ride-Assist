import 'package:flutter_test/flutter_test.dart';

import 'package:e_ride_assist/main.dart';

void main() {
  testWidgets('App starts on splash and navigates to onboarding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('E-Ride Assist'), findsWidgets);
    expect(find.text('Ride Smart • Charge Easy • Travel Green'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Find Charging Stations'), findsOneWidget);
  });
}
