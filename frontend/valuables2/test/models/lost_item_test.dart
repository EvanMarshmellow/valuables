import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/models/lost_item.dart';

void main() {
  group('LostItem Model Tests', () {
    test('fromJson should correctly parse JSON data', () {
      // Arrange
      final json = {
        'id': 'lost-item-123',
        'user_id': 'user-uuid-123',
        'x_coord': 47.6062,
        'y_coord': -122.3321,
        'item_description': 'Black laptop',
        'item_type': 'Electronics',
        'security_questions': [{'question': 'Sticker on lid?', 'answer': 'UW logo'}],
        'date_lost': '2026-02-09T16:00:00.000Z',
        'date_posted': '2026-02-10T09:00:00.000Z',
        'image_url': 'https://example.com/laptop.jpg',
        'possible_range': '500 meters',
        'has_bounty': true,
        'bounty': 50.0,
        'created_at': '2026-02-10T09:15:00.000Z',
        'flag': 'active',
      };

      // Act
      final lostItem = LostItem.fromJson(json);

      // Assert
      expect(lostItem.id, 'lost-item-123');
      expect(lostItem.userId, 'user-uuid-123');
      expect(lostItem.xCoord, 47.6062);
      expect(lostItem.yCoord, -122.3321);
      expect(lostItem.itemDescription, 'Black laptop');
      expect(lostItem.itemType, 'Electronics');
      expect(lostItem.hasBounty, true);
      expect(lostItem.bounty, 50.0);
      expect(lostItem.possibleRange, '500 meters');
      expect(lostItem.securityQuestions.length, 1);
    });

    test('toJson should correctly serialize to JSON', () {
      // Arrange
      final lostItem = LostItem(
        id: 'lost-item-456',
        userId: 'user-uuid-456',
        xCoord: 47.6547,
        yCoord: -122.3117,
        itemDescription: 'Silver phone',
        itemType: 'Electronics',
        securityQuestions: [{'question': 'Brand?', 'answer': 'Apple'}],
        dateLost: DateTime.parse('2026-02-08T11:00:00.000Z'),
        datePosted: DateTime.parse('2026-02-09T10:00:00.000Z'),
        imageUrl: 'https://example.com/phone.jpg',
        possibleRange: '1000 meters',
        hasBounty: false,
        bounty: 0.0,
        createdAt: DateTime.parse('2026-02-09T10:15:00.000Z'),
        flag: 'active',
        status: 'active',
      );

      // Act
      final json = lostItem.toJson();

      // Assert
      expect(json['user_id'], 'user-uuid-456');
      expect(json['x_coord'], 47.6547);
      expect(json['y_coord'], -122.3117);
      expect(json['item_description'], 'Silver phone');
      expect(json['has_bounty'], false);
      expect(json['bounty'], 0.0);
      expect(json['security_questions'].length, 1);
    });

    test('fromJson should correctly parse numeric bounty values', () {
      // Arrange - test with integer bounty
      final jsonWithInt = {
        'id': 'bounty-test-1',
        'user_id': 'user-uuid-bounty',
        'x_coord': 40.7128,
        'y_coord': -74.0060,
        'item_description': 'Wallet',
        'item_type': 'Wallet',
        'security_questions': null,
        'date_lost': '2026-02-07T14:00:00.000Z',
        'date_posted': '2026-02-08T08:00:00.000Z',
        'image_url': 'https://example.com/wallet.jpg',
        'possible_range': '200 meters',
        'has_bounty': true,
        'bounty': 100, // Integer value
        'created_at': '2026-02-08T08:30:00.000Z',
        'flag': 'active',
      };

      // Act
      final lostItem = LostItem.fromJson(jsonWithInt);

      // Assert
      expect(lostItem.bounty, 100.0);
      expect(lostItem.bounty, isA<double>());
    });

    test('toJson should include all required fields', () {
      // Arrange
      final lostItem = LostItem(
        id: 'complete-test',
        userId: 'user-uuid-complete',
        xCoord: 34.0522,
        yCoord: -118.2437,
        itemDescription: 'Blue jacket',
        itemType: 'Clothing',
        securityQuestions: [],
        dateLost: DateTime.parse('2026-02-05T18:00:00.000Z'),
        datePosted: DateTime.parse('2026-02-06T09:00:00.000Z'),
        imageUrl: 'https://example.com/jacket.jpg',
        possibleRange: '750 meters',
        hasBounty: true,
        bounty: 25.5,
        createdAt: DateTime.parse('2026-02-06T09:30:00.000Z'),
        flag: 'active',
        status: 'active',
      );

      // Act
      final json = lostItem.toJson();

      // Assert
      expect(json.containsKey('user_id'), true);
      expect(json.containsKey('x_coord'), true);
      expect(json.containsKey('y_coord'), true);
      expect(json.containsKey('item_description'), true);
      expect(json.containsKey('item_type'), true);
      expect(json.containsKey('date_lost'), true);
      expect(json.containsKey('date_posted'), true);
      expect(json.containsKey('has_bounty'), true);
      expect(json.containsKey('bounty'), true);
      expect(json.containsKey('security_questions'), true);
    });

    test('fromJson should handle null security question', () {
      // Arrange
      final json = {
        'id': 'no-security-question',
        'user_id': 'user-uuid-no-security',
        'x_coord': 51.5074,
        'y_coord': -0.1278,
        'item_description': 'Textbook',
        'item_type': 'Books',
        'security_questions': null,
        'date_lost': '2026-02-06T10:00:00.000Z',
        'date_posted': '2026-02-07T12:00:00.000Z',
        'image_url': 'https://example.com/book.jpg',
        'possible_range': '300 meters',
        'has_bounty': false,
        'bounty': 0.0,
        'created_at': '2026-02-07T12:15:00.000Z',
        'flag': 'found',
      };

      // Act
      final lostItem = LostItem.fromJson(json);

      // Assert
      expect(lostItem.itemDescription, 'Textbook');
      expect(lostItem.flag, 'found');
      expect(lostItem.securityQuestions, []);
    });
  });
}
