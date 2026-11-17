import 'package:flutter_test/flutter_test.dart';

import 'package:module7assignmnet/main.dart';

void main() {
  testWidgets('Shows To-Do list', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('To-Do List'), findsOneWidget);
  });
}
