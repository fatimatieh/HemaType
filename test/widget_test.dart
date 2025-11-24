import 'package:flutter_test/flutter_test.dart';
import 'package:bloodgroup/main.dart'; // adjust if your package name differs

void main() {
  testWidgets('App boots and shows Welcome screen title', (WidgetTester tester) async {
    // Pump our app
    await tester.pumpWidget(const HemaTypeApp());

    // Look for the "HemaType" title on the Welcome page
    expect(find.text('HemaType'), findsOneWidget);
  });
}
