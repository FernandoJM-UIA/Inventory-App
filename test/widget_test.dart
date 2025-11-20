import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/app.dart';

void main() {
  testWidgets('App loads DashboardScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: InventoryIberoApp(),
      ),
    );

    // Verify title, widget, or something you expect on DashboardScreen
    expect(find.text("Dashboard"), findsOneWidget);
  });
}
