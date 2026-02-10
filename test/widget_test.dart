import 'package:flutter_test/flutter_test.dart';

import 'package:smart_travel_planner/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the splash screen is shown
    expect(find.text('Smart Travel Planner'), findsOneWidget);
  });
}
