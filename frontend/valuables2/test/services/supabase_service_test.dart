import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuables2/services/supabase_service.dart';
import 'package:valuables2/models/found_item.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri());
  });

  group('SupabaseService', () {
    late MockSupabaseClient mockClient;
    late MockGoTrueClient mockAuth;

    setUp(() {
      mockClient = MockSupabaseClient();
      mockAuth = MockGoTrueClient();
      when(() => mockClient.auth).thenReturn(mockAuth);
    });

    test('getters return values from client', () {
      final mockUser = MockUser();
      when(() => mockAuth.currentUser).thenReturn(mockUser);
      when(() => mockUser.id).thenReturn('user-123');

      final service = SupabaseService(client: mockClient);

      expect(service.currentUser, isNotNull);
      expect(service.currentUserId, 'user-123');
      expect(service.isLoggedIn, isTrue);
    });

    test('addFoundItem throws when not logged in', () async {
      when(() => mockAuth.currentUser).thenReturn(null);

      final service = SupabaseService(client: mockClient);

      final item = FoundItem(
        id: '1',
        userId: 'u',
        xCoord: 0.0,
        yCoord: 0.0,
        itemDescription: 'desc',
        itemType: 'type',
        securityQuestions: [],
        dateFound: DateTime.now(),
        imageUrl: '',
        createdAt: DateTime.now(),
        flag: 'foundItem',
        status: 'active',
      );

      expect(() => service.addFoundItem(item), throwsException);
    });

    test('fetchMyFoundItems returns empty when not logged in', () async {
      when(() => mockAuth.currentUser).thenReturn(null);
      final service = SupabaseService(client: mockClient);
      final items = await service.fetchMyFoundItems();
      expect(items, isEmpty);
    });
  });
}
