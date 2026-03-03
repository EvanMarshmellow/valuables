import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuables2/services/supabase_service.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

void main() {
  group('SupabaseService - Security & Claims', () {
    late MockSupabaseClient mockClient;
    late MockGoTrueClient mockAuth;

    setUp(() {
      mockClient = MockSupabaseClient();
      mockAuth = MockGoTrueClient();
      when(() => mockClient.auth).thenReturn(mockAuth);
    });

    group('verifySecurityAnswers', () {
      test('returns true when answers match (case-insensitive)', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What color?', 'answer': 'Blue'},
        ];
        final provided = {'What color?': 'blue'};

        expect(service.verifySecurityAnswers(correct, provided), isTrue);
      });

      test('returns true when answers match with whitespace', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What brand?', 'answer': '  Nike  '},
        ];
        final provided = {'What brand?': 'nike'};

        expect(service.verifySecurityAnswers(correct, provided), isTrue);
      });

      test('returns false when answers do not match', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What color?', 'answer': 'Blue'},
        ];
        final provided = {'What color?': 'Red'};

        expect(service.verifySecurityAnswers(correct, provided), isFalse);
      });

      test('returns false when answer is missing', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What color?', 'answer': 'Blue'},
        ];
        final provided = <String, dynamic>{};

        expect(service.verifySecurityAnswers(correct, provided), isFalse);
      });

      test('returns true for multiple matching answers', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What color?', 'answer': 'Blue'},
          {'question': 'What brand?', 'answer': 'Nike'},
        ];
        final provided = {
          'What color?': 'BLUE',
          'What brand?': 'nike',
        };

        expect(service.verifySecurityAnswers(correct, provided), isTrue);
      });

      test('returns false if one of multiple answers wrong', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final correct = [
          {'question': 'What color?', 'answer': 'Blue'},
          {'question': 'What brand?', 'answer': 'Nike'},
        ];
        final provided = {
          'What color?': 'Blue',
          'What brand?': 'Adidas',
        };

        expect(service.verifySecurityAnswers(correct, provided), isFalse);
      });
    });

    group('claim methods auth checks', () {
      test('submitClaim throws when not logged in', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        expect(
          () => service.submitClaim(
            itemId: 'item-1',
            itemType: 'found',
            posterId: 'poster-1',
          ),
          throwsException,
        );
      });

      test('getMyClaims returns empty when not logged in', () async {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final claims = await service.getMyClaims();
        expect(claims, isEmpty);
      });

      test('getClaimsOnMyItems returns empty when not logged in', () async {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        final claims = await service.getClaimsOnMyItems();
        expect(claims, isEmpty);
      });

      test('verifyClaim throws when not logged in', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        expect(
          () => service.verifyClaim('claim-1'),
          throwsException,
        );
      });

      test('rejectClaim throws when not logged in', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        expect(
          () => service.rejectClaim('claim-1'),
          throwsException,
        );
      });

      test('revokeVerification throws when not logged in', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        expect(
          () => service.revokeVerification(
            claimId: 'claim-1',
            itemId: 'item-1',
            itemType: 'found',
          ),
          throwsException,
        );
      });

      test('updateItemStatus throws when not logged in', () {
        when(() => mockAuth.currentUser).thenReturn(null);
        final service = SupabaseService(client: mockClient);

        expect(
          () => service.updateItemStatus(
            itemId: 'item-1',
            itemType: 'found',
            status: 'verified',
          ),
          throwsException,
        );
      });
    });
  });
}
