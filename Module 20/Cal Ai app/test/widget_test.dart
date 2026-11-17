import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cal_ai_app/main.dart';

void main() {
  testWidgets('Onboarding flow: weight -> goal -> dinner', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());

    expect(find.text('6 / 11'), findsOneWidget);
    expect(find.text('75.0'), findsOneWidget);

    await tester.tap(find.text('lb'));
    await tester.pump();
    expect(find.text('165.3'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('7 / 11'), findsOneWidget);

    // Lose Weight, Gain Muscle and Improve Nutrition start selected.
    expect(find.byIcon(Icons.check), findsNWidgets(3));
    await tester.tap(find.text('Lose Weight'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsNWidgets(2));

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('11 / 11'), findsOneWidget);
    expect(find.text('PM'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pump();
    expect(find.text('Dinner time saved: 20:30'), findsOneWidget);
  });
}
