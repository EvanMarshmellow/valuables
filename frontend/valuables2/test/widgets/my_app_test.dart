import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:valuables2/main.dart';
import 'package:valuables2/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  Widget wrappedApp() => Provider<SupabaseService>(
        create: (_) => SupabaseService(),
        child: const MyApp(),
      );

  group('MyApp Widget Tests', () {
    testWidgets('MyApp creates MaterialApp successfully', (WidgetTester tester) async {
      await tester.pumpWidget(wrappedApp());
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('MyApp has correct title', (WidgetTester tester) async {
      await tester.pumpWidget(wrappedApp());
      final MaterialApp materialApp = tester.widget(find.byType(MaterialApp));
      expect(materialApp.title, 'Valuables App');
    });

    testWidgets('MyApp theme uses ColorScheme.fromSeed', (WidgetTester tester) async {
      await tester.pumpWidget(wrappedApp());
      final MaterialApp materialApp = tester.widget(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      expect(materialApp.theme!.colorScheme, isNotNull);
    });
  });

  group('Widget Structure Tests', () {
    testWidgets('Scaffold widget can be created', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('Test')),
            body: const Center(child: Text('Test Body')),
          ),
        ),
      );

      // Assert
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
      expect(find.text('Test Body'), findsOneWidget);
    });

    testWidgets('AppBar displays title correctly', (WidgetTester tester) async {
      // Arrange
      const testTitle = 'Lost & Found Items';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text(testTitle)),
          ),
        ),
      );

      // Assert
      expect(find.text(testTitle), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('Center widget centers its child', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Centered Text'),
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(Center), findsOneWidget);
      expect(find.text('Centered Text'), findsOneWidget);
    });

    testWidgets('Text widget displays string content', (WidgetTester tester) async {
      // Arrange
      const testString = 'No items found';

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Text(testString),
          ),
        ),
      );

      // Assert
      expect(find.text(testString), findsOneWidget);
    });
  });
}
