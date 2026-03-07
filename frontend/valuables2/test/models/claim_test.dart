import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/models/claim.dart';

void main() {
  group('Claim Model Tests', () {
    test('fromJson should correctly parse JSON data', () {
      final json = {
        'id': 'claim-123',
        'item_id': 'item-456',
        'item_type': 'found',
        'claimant_id': 'user-abc',
        'poster_id': 'user-def',
        'status': 'pending',
        'security_answers': {'What color is it?': 'Blue'},
        'message': 'I think this is mine',
        'created_at': '2026-02-26T10:00:00.000Z',
        'updated_at': '2026-02-26T10:00:00.000Z',
        'resolved_at': null,
      };

      final claim = Claim.fromJson(json);

      expect(claim.id, 'claim-123');
      expect(claim.itemId, 'item-456');
      expect(claim.itemType, 'found');
      expect(claim.claimantId, 'user-abc');
      expect(claim.posterId, 'user-def');
      expect(claim.status, 'pending');
      expect(claim.securityAnswers, {'What color is it?': 'Blue'});
      expect(claim.message, 'I think this is mine');
      expect(claim.resolvedAt, isNull);
    });

    test('fromJson parses resolved claim correctly', () {
      final json = {
        'id': 'claim-789',
        'item_id': 'item-101',
        'item_type': 'lost',
        'claimant_id': 'user-ghi',
        'poster_id': 'user-jkl',
        'status': 'verified',
        'security_answers': {'What brand?': 'Nike'},
        'message': null,
        'created_at': '2026-02-25T08:00:00.000Z',
        'updated_at': '2026-02-26T12:00:00.000Z',
        'resolved_at': '2026-02-26T12:00:00.000Z',
      };

      final claim = Claim.fromJson(json);

      expect(claim.status, 'verified');
      expect(claim.resolvedAt, isNotNull);
      expect(claim.message, isNull);
    });

    test('toJson should correctly serialize to JSON', () {
      final claim = Claim(
        id: 'claim-abc',
        itemId: 'item-def',
        itemType: 'found',
        claimantId: 'user-111',
        posterId: 'user-222',
        status: 'pending',
        securityAnswers: {'What color?': 'Red'},
        message: 'Claim message',
        createdAt: DateTime.parse('2026-02-26T10:00:00.000Z'),
        updatedAt: DateTime.parse('2026-02-26T10:00:00.000Z'),
      );

      final json = claim.toJson();

      expect(json['id'], 'claim-abc');
      expect(json['item_id'], 'item-def');
      expect(json['item_type'], 'found');
      expect(json['claimant_id'], 'user-111');
      expect(json['poster_id'], 'user-222');
      expect(json['status'], 'pending');
      expect(json['security_answers'], {'What color?': 'Red'});
      expect(json['message'], 'Claim message');
      expect(json['resolved_at'], isNull);
    });

    test('fromJson and toJson should be reversible', () {
      final originalJson = {
        'id': 'claim-reversible',
        'item_id': 'item-rev',
        'item_type': 'lost',
        'claimant_id': 'user-aaa',
        'poster_id': 'user-bbb',
        'status': 'rejected',
        'security_answers': {'How many keys?': '3'},
        'message': null,
        'created_at': '2026-02-26T08:00:00.000Z',
        'updated_at': '2026-02-26T09:00:00.000Z',
        'resolved_at': '2026-02-26T09:00:00.000Z',
      };

      final claim = Claim.fromJson(originalJson);
      final resultJson = claim.toJson();

      expect(resultJson['id'], originalJson['id']);
      expect(resultJson['item_id'], originalJson['item_id']);
      expect(resultJson['item_type'], originalJson['item_type']);
      expect(resultJson['claimant_id'], originalJson['claimant_id']);
      expect(resultJson['poster_id'], originalJson['poster_id']);
      expect(resultJson['status'], originalJson['status']);
      expect(resultJson['security_answers'], originalJson['security_answers']);
    });

    test('fromJson handles null security_answers', () {
      final json = {
        'id': 'claim-null',
        'item_id': 'item-null',
        'item_type': 'found',
        'claimant_id': 'user-x',
        'poster_id': 'user-y',
        'status': 'pending',
        'security_answers': null,
        'message': 'No security question',
        'created_at': '2026-02-26T10:00:00.000Z',
        'updated_at': '2026-02-26T10:00:00.000Z',
        'resolved_at': null,
      };

      final claim = Claim.fromJson(json);

      expect(claim.securityAnswers, isNull);
      expect(claim.message, 'No security question');
    });

    test('status values are consistent strings', () {
      // Verify the status vocabulary we expect
      const validStatuses = ['pending', 'verified', 'rejected', 'cancelled'];

      for (final status in validStatuses) {
        final json = {
          'id': 'claim-$status',
          'item_id': 'item-$status',
          'item_type': 'found',
          'claimant_id': 'user-1',
          'poster_id': 'user-2',
          'status': status,
          'security_answers': null,
          'message': null,
          'created_at': '2026-02-26T10:00:00.000Z',
          'updated_at': '2026-02-26T10:00:00.000Z',
          'resolved_at': null,
        };

        final claim = Claim.fromJson(json);
        expect(claim.status, status);
      }
    });
  });
}
