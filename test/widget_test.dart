import 'package:flutter_test/flutter_test.dart';
import 'package:hci_parkison_patient/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Since MyApp uses MultiProvider, we need to ensure it can be pumped.
    await tester.pumpWidget(const MyApp());

    // Verify that the splash screen or something is shown
    // This is a simple test just to ensure the app builds and starts
    expect(find.byType(MyApp), findsOneWidget);
  });
}
