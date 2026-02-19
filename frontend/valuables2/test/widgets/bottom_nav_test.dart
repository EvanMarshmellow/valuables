import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuables2/widgets/bottom_nav_bar.dart';

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'getAll') {
          return <String, dynamic>{};
        }
        return null;
      },
    );

    await Supabase.initialize(
      url: 'https://fake-url.supabase.co',
      anonKey: 'fake-anon-key-for-testing',
    );
  });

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
