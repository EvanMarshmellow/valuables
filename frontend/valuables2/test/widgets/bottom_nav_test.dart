import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/widgets/bottom_nav_bar.dart';

void main() {
  testWidgets('BottomNav builds and changes tab', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: BottomNav()));

    // Initial index should be 0 (home)
    final bar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(bar.currentIndex, 0);

    // Tap the Add icon
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final barAfter = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(barAfter.currentIndex, 1);
  });
}
