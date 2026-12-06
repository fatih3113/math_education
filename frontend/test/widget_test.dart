import 'package:flutter_test/flutter_test.dart';
import 'package:math_buddy/main.dart';

void main() {
  testWidgets('App starts without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const MathBuddyApp());
    expect(find.byType(MathBuddyApp), findsOneWidget);
  });
}
