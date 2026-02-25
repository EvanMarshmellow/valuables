import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/found_item.dart';
import '../models/lost_item.dart';
import '../models/user.dart' as models;
import 'package:flutter/material.dart';
import '../screens/chat/message.dart';

class SupabaseService {
  final SupabaseClient _client;

  SupabaseService({SupabaseClient? client}) 
      : _client = client ?? Supabase.instance.client;

  // Authentication Methods
  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  String? get currentUserId => currentUser?.id;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email, 
      password: password);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email, 
      password: password);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  // Fetch user profile
  Future<models.User?> getUserProfile(String userId) async {
    final response = await _client
      .from('users')
      .select()
      .eq('id', userId)
      .maybeSingle();

    if (response == null) return null;
    return models.User.fromJson(response);
  }

  // Update username
  Future<void> updateUsername(String newUsername) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client.from('users').update({
      'username': newUsername.trim().toLowerCase(),
    }).eq('id', currentUserId!);
  }

  // Update location
  Future<void> updateLocation({
    required double lat,
    required double lng,
    required bool serviceOn,
  }) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client.from('users').update({
      'x_coord': lat,
      'y_coord': lng,
      'location_service_on': serviceOn,
    }).eq('id', currentUserId!);
  }

  // Update online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client.from('users').update({
      'is_online': isOnline,
    }).eq('id', currentUserId!);
  }

  // Found Item Methods
  Future<List<FoundItem>> fetchFoundItems({int limit = 10}) async {
    final response = await _client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => FoundItem.fromJson(json))
        .toList();
  }

  Future<void> addFoundItem(FoundItem item) async {
    if (!isLoggedIn) {
      throw Exception('User must be logged in to add a found item.');
    }

    final itemData = item.toJson();
    itemData['user_id'] = currentUserId;

    await _client.from('found_item_pin').insert(itemData);
  }

  Future<List<FoundItem>> fetchMyFoundItems() async {
    if (!isLoggedIn) {
      return [];
    }
    
    final response = await _client
        .from('found_item_pin')
        .select()
        .eq('user_id', currentUserId!)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => FoundItem.fromJson(item))
        .toList();
  }

  // Lost Item Methods
  Future<List<LostItem>> fetchLostItems() async {
    final response = await _client
        .from('lost_item_pin')
        .select()
        .order('date_posted', ascending: false);

    return (response as List).map((item) => LostItem.fromJson(item)).toList();
  }

  Future<void> addLostItem(LostItem item) async {
    if (!isLoggedIn) {
      throw Exception('Must be logged in to add lost items');
    }
    
    final itemData = item.toJson();
    itemData['user_id'] = currentUserId!;
    
    await _client.from('lost_item_pin').insert(itemData);
  }
  
  Future<List<LostItem>> fetchMyLostItems() async {
    if (!isLoggedIn) {
      return [];
    }
    
    final response = await _client
        .from('lost_item_pin')
        .select()
        .eq('user_id', currentUserId!)
        .order('date_posted', ascending: false);

    return (response as List).map((item) => LostItem.fromJson(item)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchRecentChats() async {
    if (!isLoggedIn) return [];

    // 1. Fetch messages and JOIN the users table for both sender and receiver
    final response = await _client
        .from('message')
        .select('''
        *,
        sender:user_from ( username ),
        receiver:user_to ( username )
      ''')
        .or('user_from.eq.$currentUserId,user_to.eq.$currentUserId')
        .order('created_at', ascending: false);

    final List<dynamic> data = response;

    // 2. Filter in Dart to only keep the LATEST message for each conversation partner
    final Map<String, Map<String, dynamic>> latestMessages = {};

    for (var message in data) {
      final otherId = message['user_from'] == currentUserId
          ? message['user_to']
          : message['user_from'];

      // Because we ordered by created_at DESC, the first time we see
      // an ID, it is the most recent message.
      if (!latestMessages.containsKey(otherId)) {
        latestMessages[otherId] = message;
      }
    }

    return latestMessages.values.toList();
  }

  /// Streams messages between the current user and a specific receiver.
  Stream<List<Message>> getMessages(String receiverId) {
    return _client
        .from('message')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((maps) {
      return maps
          .map((item) => Message.fromJson(item, currentUserId!))
          .where((m) =>
      (m.userFrom == currentUserId && m.userTo == receiverId) ||
          (m.userFrom == receiverId && m.userTo == currentUserId)
      )
          .toList();
    });
  }

  /// Saves a message to a specific receiver.
  /// No longer uses _getUserTo(); receiverId is now required.
  Future<void> saveMessage(String content, {required String receiverId}) async {
    if (!isLoggedIn) throw Exception('Must be logged in to send messages');

    final message = Message.create(
        content: content,
        userFrom: currentUserId!,
        userTo: receiverId
    );

    await _client.from('message').insert(message.toMap());
  }

  Future<void> markAsRead(String messageId) async {
    await _client
        .from('message')
        .update({'mark_as_read': true})
        .eq('id', messageId);
  }

  Stream<void> streamRecentChats() {
    return _client
        .from('message')
        .stream(primaryKey: ['id'])
    // We don't care about the data here, just that SOMETHING changed
        .map((event) => null);
  }
}