import 'package:flutter_test/flutter_test.dart';
import 'package:atheer_app/main.dart';

void main() {
  testWidgets('AtheerToonApp boots to home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const AtheerToonApp());
    await tester.pumpAndSettle();

    expect(find.text('أثير تون'), findsOneWidget);
    expect(find.text('الأعمال الرائجة'), findsOneWidget);
  });
}
