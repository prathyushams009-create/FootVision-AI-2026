
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('FootVision AI app launches successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FootVisionApp());

    await tester.pump();

    expect(find.byType(FootVisionApp), findsOneWidget);
  });
}
