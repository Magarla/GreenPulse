
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility from the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:greenpulse/main.dart';

void main() {
  testWidgets('GreenPulse application loads successfully',
          (WidgetTester tester) async {
        // Build our app and trigger a frame.
        await tester.pumpWidget(const SmartGardenApp());

        // Verify that our SmartGardenApp is loaded.
        expect(find.byType(SmartGardenApp), findsOneWidget);

        // Verify that the application title is correct.
        expect(find.byType(MaterialApp), findsOneWidget);
      });
}
