import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/models/claim.dart';
import 'package:valuables2/widgets/claim_review_banner.dart';

Claim _makeClaim({
  String status = 'pending',
  Map<String, dynamic>? securityAnswers,
  String? message,
}) {
  return Claim(
    id: 'claim-1',
    itemId: 'item-1',
    itemType: 'found',
    claimantId: 'claimant-1',
    posterId: 'poster-1',
    status: status,
    securityAnswers: securityAnswers,
    message: message,
    createdAt: DateTime(2026, 2, 26),
    updatedAt: DateTime(2026, 2, 26),
  );
}

void main() {
  group('ClaimReviewBanner', () {
    testWidgets('shows pending status with verify/reject buttons',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'pending',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pending Verification'), findsOneWidget);
      expect(find.text('Q: What color is it?'), findsOneWidget);
      expect(find.text('A: Blue'), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
    });

    testWidgets('shows verified status with revoke button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'verified',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Revoke Verification'), findsOneWidget);
      // Should not show verify/reject buttons
      expect(find.text('Verify'), findsNothing);
      expect(find.text('Reject'), findsNothing);
    });

    testWidgets('shows rejected status without action buttons',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'rejected',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Rejected'), findsOneWidget);
      // No action buttons for rejected
      expect(find.text('Verify'), findsNothing);
      expect(find.text('Reject'), findsNothing);
      expect(find.text('Revoke Verification'), findsNothing);
    });

    testWidgets('shows message when no security answers', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'pending',
                message: 'I think this is my wallet',
              ),
            ),
          ),
        ),
      );

      expect(find.text('I think this is my wallet'), findsOneWidget);
    });

    testWidgets('verify button shows confirmation dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'pending',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();

      expect(find.text('Verify Claim'), findsOneWidget);
      expect(
        find.text(
          'Are you sure the answer is correct? '
          'The item will be marked as verified and hidden from the map.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('reject button shows confirmation dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'pending',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();

      expect(find.text('Reject Claim'), findsOneWidget);
      expect(
        find.text(
          'Are you sure the answer is incorrect? '
          'The claim will be rejected.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('revoke button shows confirmation dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'verified',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Revoke Verification'));
      await tester.pumpAndSettle();

      expect(find.text('Revoke Verification'), findsWidgets);
      expect(
        find.text(
          'This will undo the verification. '
          'The item will reappear on the map as active.',
        ),
        findsOneWidget,
      );
    });
  });
}
