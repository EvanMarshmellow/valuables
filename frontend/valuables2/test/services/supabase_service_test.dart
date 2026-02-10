import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/models/found_item.dart';
import 'package:valuables2/models/lost_item.dart';

void main() {
  group('SupabaseService Structure Tests', () {
    test('FoundItem can be created with required fields', () {
      // Arrange & Act
      final foundItem = FoundItem(
        id: 'test-id',
        xCoord: 47.6547,
        yCoord: -122.3117,
        itemDescription: 'Test item',
        itemType: 'Test',
        dateFound: DateTime.now(),
        finder: 'Tester',
        imageUrl: 'https://example.com/test.jpg',
        createdAt: DateTime.now(),
        flag: 'active',
      );

      // Assert
      expect(foundItem, isNotNull);
      expect(foundItem.itemDescription, 'Test item');
      expect(foundItem.finder, 'Tester');
    });

    test('LostItem can be created with required fields including bounty', () {
      // Arrange & Act
      final lostItem = LostItem(
        id: 'test-id',
        xCoord: 47.6547,
        yCoord: -122.3117,
        itemDescription: 'Test lost item',
        itemType: 'Test',
        dateLost: DateTime.now(),
        datePosted: DateTime.now(),
        itemOwner: 'Test Owner',
        imageUrl: 'https://example.com/test.jpg',
        possibleRange: '500m',
        hasBonus: true,
        bounty: 25.50,
        createdAt: DateTime.now(),
        flag: 'active',
      );

      // Assert
      expect(lostItem, isNotNull);
      expect(lostItem.itemDescription, 'Test lost item');
      expect(lostItem.bounty, 25.50);
      expect(lostItem.hasBonus, true);
    });

    test('FoundItem and LostItem have proper date handling', () {
      // Arrange
      final testDate = DateTime.parse('2026-02-10T12:00:00.000Z');
      
      final foundItem = FoundItem(
        id: 'date-test',
        xCoord: 47.6547,
        yCoord: -122.3117,
        itemDescription: 'Date test item',
        itemType: 'Test',
        dateFound: testDate,
        finder: 'Tester',
        imageUrl: 'https://example.com/test.jpg',
        createdAt: testDate,
        flag: 'active',
      );

      // Act & Assert
      expect(foundItem.dateFound, testDate);
      expect(foundItem.createdAt, testDate);
    });

    test('FoundItem toJson includes coordinates and description', () {
      // Arrange
      final foundItem = FoundItem(
        id: 'json-test',
        xCoord: 40.7128,
        yCoord: -74.0060,
        itemDescription: 'NYC Test Item',
        itemType: 'Test',
        dateFound: DateTime.now(),
        finder: 'Test Finder',
        imageUrl: 'https://example.com/nyc.jpg',
        createdAt: DateTime.now(),
        flag: 'active',
      );

      // Act
      final json = foundItem.toJson();

      // Assert
      expect(json['x_coord'], 40.7128);
      expect(json['y_coord'], -74.0060);
      expect(json['item_description'], 'NYC Test Item');
      expect(json['finder'], 'Test Finder');
    });

    test('LostItem toJson includes bounty and owner information', () {
      // Arrange
      final lostItem = LostItem(
        id: 'bounty-test',
        xCoord: 34.0522,
        yCoord: -118.2437,
        itemDescription: 'LA Lost Item',
        itemType: 'Valuable',
        dateLost: DateTime.now(),
        datePosted: DateTime.now(),
        itemOwner: 'John Doe',
        imageUrl: 'https://example.com/la.jpg',
        possibleRange: '1000m',
        hasBonus: true,
        bounty: 100.0,
        createdAt: DateTime.now(),
        flag: 'active',
      );

      // Act
      final json = lostItem.toJson();

      // Assert
      expect(json['item_owner'], 'John Doe');
      expect(json['bounty'], 100.0);
      expect(json['has_bonus'], true);
      expect(json['possible_range'], '1000m');
    });
  });
}
