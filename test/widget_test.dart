import 'package:flutter_test/flutter_test.dart';
import 'package:manhwa_zone/main.dart';

void main() {
  testWidgets('ManhwaZoneApp boots to home screen without login or ads', (WidgetTester tester) async {
    await tester.pumpWidget(const ManhwaZoneApp());
    await tester.pumpAndSettle();

    expect(find.text('مانهوا زون'), findsOneWidget);
    expect(find.text('المصادر المثبتة'), findsOneWidget);
  });
}
