import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuables2/services/supabase_service.dart';
import 'package:valuables2/screens/home/home_screen.dart';
import 'package:valuables2/screens/add_item/add_item_screen.dart';
import 'package:valuables2/screens/chat/chat_screen.dart';
import 'package:valuables2/screens/map/map_screen.dart';
import 'package:valuables2/screens/chat/chat_list_screen.dart';

Widget withProvider(Widget child) => Provider<SupabaseService>(
  create: (_) => SupabaseService(),
  child: MaterialApp(home: child),
);

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getAll') return <String, dynamic>{};
            return null;
          },
        );
    await Supabase.initialize(
      url: 'https://fake-url.supabase.co',
      anonKey: 'fake-anon-key-for-testing',
    );
  });

  testWidgets('HomeScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(withProvider(const HomeScreen()));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('AddItemScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(withProvider(const AddItemScreen()));
    expect(find.byType(AddItemScreen), findsOneWidget);
  });

  testWidgets('ChatListScreen builds', (WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(withProvider(const ChatListScreen()));
    await tester.pump();
    expect(find.byType(ChatListScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
});

  testWidgets('ChatScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      withProvider(
        const ChatScreen(receiverId: 'test-id', receiverName: 'Test User'),
      ),
    );
    expect(find.byType(ChatScreen), findsOneWidget);
  });

  testWidgets('MapScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(withProvider(const MapScreen()));
    expect(find.byType(MapScreen), findsOneWidget);
  });
}
