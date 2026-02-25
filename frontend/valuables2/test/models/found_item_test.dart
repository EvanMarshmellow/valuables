import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/models/found_item.dart';

void main() {
  group('FoundItem Model Tests', () {
    test('fromJson should correctly parse JSON data', () {
      // Arrange
      final json = {
        'id': 'test-id-123',
        'user_id': 'user-uuid-123',
        'x_coord': 47.6547,
        'y_coord': -122.3117,
        'item_description': 'Blue water bottle',
        'item_type': 'Bottle',
        'security_questions': [
          {'question': 'What brand?', 'answer': 'Nalgene'},
        ],
        'date_found': '2026-02-10T10:00:00.000Z',
        'image_url': 'https://example.com/image.jpg',
        'created_at': '2026-02-10T10:30:00.000Z',
        'flag': 'active',
      };

      // Act
      final foundItem = FoundItem.fromJson(json);

      // Assert
      expect(foundItem.id, 'test-id-123');
      expect(foundItem.userId, 'user-uuid-123');
      expect(foundItem.xCoord, 47.6547);
      expect(foundItem.yCoord, -122.3117);
      expect(foundItem.itemDescription, 'Blue water bottle');
      expect(foundItem.itemType, 'Bottle');
      expect(foundItem.securityQuestions.length, 1);
      expect(foundItem.flag, 'active');
    });

    test('toJson should correctly serialize to JSON', () {
      // Arrange
      final foundItem = FoundItem(
        id: 'test-id-456',
        userId: 'user-uuid-456',
        xCoord: 47.6547,
        yCoord: -122.3117,
        itemDescription: 'Red backpack',
        itemType: 'Backpack',
        securityQuestions: [
          {'question': 'Brand?', 'answer': 'Nike'},
        ],
        dateFound: DateTime.parse('2026-02-10T14:00:00.000Z'),
        imageUrl: 'https://example.com/backpack.jpg',
        createdAt: DateTime.parse('2026-02-10T14:30:00.000Z'),
        flag: 'active',
        status: 'active',
      );

      // Act
      final json = foundItem.toJson();

      // Assert
      expect(json['user_id'], 'user-uuid-456');
      expect(json['x_coord'], 47.6547);
      expect(json['y_coord'], -122.3117);
      expect(json['item_description'], 'Red backpack');
      expect(json['item_type'], 'Backpack');
      expect(json['security_questions'].length, 1);
    });

    test('fromJson should handle null security question', () {
      // Arrange
      final json = {
        'id': 'test-id-789',
        'user_id': 'user-uuid-789',
        'x_coord': 40.7128,
        'y_coord': -74.0060,
        'item_description': 'Keys',
        'item_type': 'Keys',
        'security_questions': null,
        'date_found': '2026-02-09T08:00:00.000Z',
        'finder': 'Alice Johnson',
        'image_url': 'https://example.com/keys.jpg',
        'created_at': '2026-02-09T08:15:00.000Z',
        'flag': 'claimed',
      };

      // Act
      final foundItem = FoundItem.fromJson(json);

      // Assert
      expect(foundItem.itemDescription, 'Keys');
      expect(foundItem.securityQuestions, []);
    });

    test('fromJson and toJson should be reversible', () {
      // Arrange
      final originalJson = {
        'id': 'reversible-test',
        'user_id': 'user-uuid-reverse',
        'x_coord': 34.0522,
        'y_coord': -118.2437,
        'item_description': 'Sunglasses',
        'item_type': 'Accessories',
        'security_questions': [
          {'question': 'Color?', 'answer': 'Black'},
        ],
        'date_found': '2026-02-08T12:00:00.000Z',
        'image_url': 'https://example.com/sunglasses.jpg',
        'created_at': '2026-02-08T12:20:00.000Z',
        'flag': 'active',
      };

      // Act
      final foundItem = FoundItem.fromJson(originalJson);
      final resultJson = foundItem.toJson();

      // Assert
      expect(resultJson['user_id'], originalJson['user_id']);
      expect(resultJson['x_coord'], originalJson['x_coord']);
      expect(resultJson['y_coord'], originalJson['y_coord']);
      expect(resultJson['item_description'], originalJson['item_description']);
      expect(resultJson['item_type'], originalJson['item_type']);
      expect(
        resultJson['security_questions'],
        originalJson['security_questions'],
      );
    });
  });
}
