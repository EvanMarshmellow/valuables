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
      expect(find.text('Approve'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
    });

    testWidgets('shows approved status with revoke button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClaimReviewBanner(
              claim: _makeClaim(
                status: 'approved',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('Revoke Approval'), findsOneWidget);
      // Should not show approve/reject buttons
      expect(find.text('Approve'), findsNothing);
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
      expect(find.text('Approve'), findsNothing);
      expect(find.text('Reject'), findsNothing);
      expect(find.text('Revoke Approval'), findsNothing);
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

    testWidgets('approve button shows confirmation dialog', (tester) async {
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

      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(find.text('Approve Claim'), findsOneWidget);
      expect(
        find.text(
          'Are you sure the answer is correct? '
          'The claim will be approved.',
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
                status: 'approved',
                securityAnswers: {'What color is it?': 'Blue'},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Revoke Approval'));
      await tester.pumpAndSettle();

      expect(find.text('Revoke Approval'), findsWidgets);
      expect(
        find.text(
          'This will undo the approval. '
          'The claim will return to pending status.',
        ),
        findsOneWidget,
      );
    });
  });
}
