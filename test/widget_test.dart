import 'package:flutter_test/flutter_test.dart';
import 'package:e_ride_assist/main.dart';

void main() {
  testWidgets('Splash screen renders app title', (WidgetTester tester) async {
    await tester.pumpWidget(const ERideAssistApp());
    expect(find.text('E-Ride Assist'), findsOneWidget);
  });
}
