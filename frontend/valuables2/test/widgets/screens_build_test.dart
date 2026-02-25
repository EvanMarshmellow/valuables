import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuables2/screens/home/home_screen.dart';
import 'package:valuables2/screens/add_item/add_item_screen.dart';
import 'package:valuables2/screens/chat/chat_screen.dart';
import 'package:valuables2/screens/map/map_screen.dart';
import 'package:valuables2/screens/chat/chat_list_screen.dart';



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

  testWidgets('HomeScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('AddItemScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddItemScreen()));
    expect(find.byType(AddItemScreen), findsOneWidget);
  });

  testWidgets('ChatScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ChatListScreen()));
    expect(find.byType(ChatScreen), findsOneWidget);
  });

  // testWidgets('ChatScreen builds', (WidgetTester tester) async {
  //   await tester.pumpWidget(const MaterialApp(home: ChatScreen()));
  //   expect(find.byType(ChatScreen), findsOneWidget);
  // });

  testWidgets('MapScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapScreen()));
    expect(find.byType(MapScreen), findsOneWidget);
  });
}
