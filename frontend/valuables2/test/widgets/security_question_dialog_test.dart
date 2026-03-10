import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/widgets/security_question_dialog.dart';

void main() {
  group('SecurityQuestionDialog', () {
    testWidgets('renders with security question', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  SecurityQuestionDialog.show(
                    context: context,
                    itemId: 'item-1',
                    itemType: 'found',
                    posterId: 'poster-1',
                    securityQuestion: 'What color is it?',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Dialog should be visible
      expect(find.text('Claim This Item'), findsOneWidget);
      expect(find.text('What color is it?'), findsOneWidget);
      expect(find.text('Submit Claim'), findsOneWidget);

      // Answer hint should show
      expect(find.text('Your answer...'), findsOneWidget);
    });

    testWidgets('renders without security question', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  SecurityQuestionDialog.show(
                    context: context,
                    itemId: 'item-2',
                    itemType: 'lost',
                    posterId: 'poster-2',
                    securityQuestion: '',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Dialog visible but no question box
      expect(find.text('Claim This Item'), findsOneWidget);
      expect(find.text('Your message...'), findsOneWidget);

      // The question-specific hint should not appear
      expect(find.text('Your answer...'), findsNothing);
    });

    testWidgets('shows error when submitting empty answer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  SecurityQuestionDialog.show(
                    context: context,
                    itemId: 'item-3',
                    itemType: 'found',
                    posterId: 'poster-3',
                    securityQuestion: 'What brand?',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Tap submit without entering answer
      await tester.tap(find.text('Submit Claim'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your answer'), findsOneWidget);
    });

    testWidgets('close button dismisses dialog', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await SecurityQuestionDialog.show(
                    context: context,
                    itemId: 'item-4',
                    itemType: 'found',
                    posterId: 'poster-4',
                    securityQuestion: 'Test?',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Find and tap the close button (X icon)
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(result, false);
    });

    testWidgets('dialog shows verification description text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  SecurityQuestionDialog.show(
                    context: context,
                    itemId: 'item-5',
                    itemType: 'found',
                    posterId: 'poster-5',
                    securityQuestion: 'What color?',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'To verify your ownership, please answer the following question:'),
        findsOneWidget,
      );
    });
  });
}
