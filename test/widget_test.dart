import 'package:flutter_test/flutter_test.dart';

import 'package:ping_pong/main.dart';

void main() {
  testWidgets('App launches to the main menu', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('PING PONG'), findsOneWidget);
    expect(find.text('SOLO'), findsOneWidget);
    expect(find.text('MULTIJOUEUR'), findsOneWidget);
  });
}
