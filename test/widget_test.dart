import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App opens on splash then onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const RepairApp());
    await tester.pump();
    expect(find.byType(RepairApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Алгасах'), findsOneWidget);
  });
}
