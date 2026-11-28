import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:responsive_dashboard/main.dart';

void main() {
  testWidgets('Dashboard renders and dark mode toggles', (tester) async {
    await tester.pumpWidget(const DashboardApp());

    expect(find.text('Student Dashboard'), findsOneWidget);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pump();

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });
}
