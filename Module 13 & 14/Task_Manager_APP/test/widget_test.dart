import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:task_manager_app/Myapp.dart';

void main() {
  testWidgets('App starts on splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const Myapp());

    expect(find.byType(MaterialApp), findsOneWidget);

    // Let the splash delay finish so no timers are left pending.
    await tester.pump(const Duration(seconds: 4));
  });
}
