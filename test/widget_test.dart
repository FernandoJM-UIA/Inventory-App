import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Corrected Import Path
import '../lib/app.dart';

void main() {
  group('IMS Application Tests', () {

    // Test 1: Check if the app loads and shows the MainScaffold (due to bypass)
    testWidgets('App starts and shows Main Scaffold content', (WidgetTester tester) async {
      // Use InventoryApp, which is the root widget class defined in app.dart
      await tester.pumpWidget(const InventoryApp());

      // Wait a moment for Firebase initialization and state to settle.
      await tester.pumpAndSettle();

      // Since the login is bypassed, we should see the 'Inventory Articles' header on the Product List Screen.
      expect(find.text('Inventory Articles (3)'), findsOneWidget, reason: 'Should find the Product List title after bypass');
      expect(find.widgetWithText(FloatingActionButton, 'Add New Product'), findsOneWidget, reason: 'Should find the Add button');
      expect(find.text('Ergonomic Office Chair'), findsOneWidget, reason: 'Should find seeded product data');
    });

    // Test 2: Verify the theme toggle functionality
    testWidgets('Theme toggle switches mode', (WidgetTester tester) async {
      await tester.pumpWidget(const InventoryApp());
      await tester.pumpAndSettle();

      // Find the theme toggle button (moon icon in the primary AppBar/Sidebar)
      final toggleFinder = find.byIcon(Icons.nightlight_round);

      // Tap the theme toggle button
      await tester.tap(toggleFinder.first);
      await tester.pump(); // Rebuild the widget after the tap

      // Now it should be in Dark Mode, showing the Sun icon
      expect(find.byIcon(Icons.wb_sunny), findsOneWidget, reason: 'Theme should switch to dark mode (sun icon)');
    });
  });
}