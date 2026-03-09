import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/found_item.dart';
import '../models/lost_item.dart';
import '../models/user.dart' as models;
import '../models/claim.dart';
// import 'package:flutter/material.dart';
import '../screens/chat/message.dart';
import 'dart:typed_data';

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
    return await _client.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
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

  /// Fetches the average rating for a given user directly from the ratings table.
  /// This is more reliable than reading users.rating which can fall out of sync.
  Future<double?> getUserRating(String userId) async {
    final response = await _client
        .from('ratings')
        .select('rating')
        .eq('rated_id', userId);

    final list = response as List;
    if (list.isEmpty) return null;

    final avg =
        list
            .map((r) => (r['rating'] as num).toDouble())
            .reduce((a, b) => a + b) /
        list.length;
    return avg;
  }

  /// Fetches username from users table and computes live average rating
  /// from the ratings table. Returns a map with 'username' and 'rating' keys.
  Future<Map<String, dynamic>?> getUsernameAndRating(String userId) async {
    // Fetch username
    final userRes = await _client
        .from('users')
        .select('username')
        .eq('id', userId)
        .maybeSingle();

    if (userRes == null) return null;

    // Compute live average from ratings table
    final ratingsRes = await _client
        .from('ratings')
        .select('rating')
        .eq('rated_id', userId);

    final list = ratingsRes as List;
    double? avg;
    if (list.isNotEmpty) {
      avg =
          list
              .map((r) => (r['rating'] as num).toDouble())
              .reduce((a, b) => a + b) /
          list.length;
    }

    return {'username': userRes['username'], 'rating': avg};
  }

  // Update username
  Future<void> updateUsername(String newUsername) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client
        .from('users')
        .update({'username': newUsername.trim().toLowerCase()})
        .eq('id', currentUserId!);
  }

  // Update location
  Future<void> updateLocation({
    required double lat,
    required double lng,
    required bool serviceOn,
  }) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client
        .from('users')
        .update({
          'x_coord': lat,
          'y_coord': lng,
          'location_service_on': serviceOn,
        })
        .eq('id', currentUserId!);
  }

  // Update online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    if (!isLoggedIn) throw Exception('Not logged in');

    await _client
        .from('users')
        .update({'is_online': isOnline})
        .eq('id', currentUserId!);
  }

  // Found Item Methods
  Future<List<FoundItem>> fetchFoundItems({int limit = 10}) async {
    final response = await _client
        .from('found_item_pin')
        .select()
        .neq('status', 'verified')
        .order('created_at', ascending: false);

    return (response as List).map((json) => FoundItem.fromJson(json)).toList();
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

    return (response as List).map((item) => FoundItem.fromJson(item)).toList();
  }

  // Lost Item Methods
  Future<List<LostItem>> fetchLostItems() async {
    final response = await _client
        .from('lost_item_pin')
        .select()
        .neq('status', 'verified')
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

  // Claim Methods
  Future<Claim> submitClaim({
    required String itemId,
    required String itemType,
    required String posterId,
    Map<String, dynamic>? securityAnswers,
    String? message,
  }) async {
    if (!isLoggedIn) throw Exception('Must be logged in to submit claims');

    final claimData = {
      'item_id': itemId,
      'item_type': itemType,
      'claimant_id': currentUserId!,
      'poster_id': posterId,
      'status': 'pending',
      'security_answers': securityAnswers,
      'message': message,
    };

    final response = await _client
        .from('claims')
        .insert(claimData)
        .select()
        .single();

    return Claim.fromJson(response);
  }

  // Get claims I've made (as claimant)
  Future<List<Claim>> getMyClaims() async {
    if (!isLoggedIn) return [];

    final response = await _client
        .from('claims')
        .select()
        .eq('claimant_id', currentUserId!)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Claim.fromJson(json)).toList();
  }

  // Get claims on my items (as poster)
  Future<List<Claim>> getClaimsOnMyItems() async {
    if (!isLoggedIn) return [];

    final response = await _client
        .from('claims')
        .select()
        .eq('poster_id', currentUserId!)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Claim.fromJson(json)).toList();
  }

  // Approve a claim (only poster can do this)
  Future<void> approveClaim(String claimId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client
        .from('claims')
        .update({'status': 'approved'})
        .eq('id', claimId);
  }

  // Revoke approval on a claim (only poster can do this)
  // Sets claim back to pending and item back to active
  Future<void> revokeApproval({
    required String claimId,
    required String itemId,
    required String itemType,
  }) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client
        .from('claims')
        .update({
          'status': 'pending',
          'updated_at': DateTime.now().toIso8601String(),
          'resolved_at': null,
        })
        .eq('id', claimId);

    await updateItemStatus(
      itemId: itemId,
      itemType: itemType,
      status: 'active',
    );
  }

  // Reject a claim (only poster can do this)
  Future<void> rejectClaim(String claimId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client
        .from('claims')
        .update({'status': 'rejected'})
        .eq('id', claimId);
  }

  // Cancel a claim (only claimant can do this)
  Future<void> cancelClaim(String claimId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client
        .from('claims')
        .update({'status': 'cancelled'})
        .eq('id', claimId);
  }

  Future<void> submitRating({
    required String claimId,
    required String ratedUserId,
    required int rating,
  }) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client.from('ratings').insert({
      'claim_id': claimId,
      'rater_id': currentUserId!,
      'rated_id': ratedUserId,
      'rating': rating,
    });

    final response = await _client
        .from('ratings')
        .select('rating')
        .eq('rated_id', ratedUserId);

    final ratings = (response as List).map((r) => r['rating'] as int).toList();
    final avg = ratings.reduce((a, b) => a + b) / ratings.length;

    await _client.from('users').update({'rating': avg}).eq('id', ratedUserId);
  }

  Future<void> resolveClaim(String claimId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    await _client
        .from('claims')
        .update({'status': 'resolved'})
        .eq('id', claimId);
  }

  Future<Claim?> getApprovedClaimBetween(String otherUserId) async {
    if (!isLoggedIn) return null;

    final response = await _client
        .from('claims')
        .select()
        .eq('poster_id', currentUserId!)
        .eq('claimant_id', otherUserId)
        .eq('status', 'approved')
        .maybeSingle();

    if (response == null) return null;
    return Claim.fromJson(response);
  }

  // Verify security answers
  bool verifySecurityAnswers(
    List<Map<String, String>> correctAnswers,
    Map<String, dynamic> providedAnswers,
  ) {
    for (var qa in correctAnswers) {
      final question = qa['question'];
      final correctAnswer = qa['answer']?.toLowerCase().trim();
      final providedAnswer = providedAnswers[question]?.toLowerCase().trim();

      if (correctAnswer != providedAnswer) {
        return false;
      }
    }
    return true;
  }

  // Update item status
  Future<void> updateItemStatus({
    required String itemId,
    required String itemType,
    required String status,
  }) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    final table = itemType == 'found' ? 'found_item_pin' : 'lost_item_pin';

    await _client.from(table).update({'status': status}).eq('id', itemId);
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
              .where(
                (m) =>
                    (m.userFrom == currentUserId && m.userTo == receiverId) ||
                    (m.userFrom == receiverId && m.userTo == currentUserId),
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
      userTo: receiverId,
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
        .map((_) {});
  }
  Future<String> uploadProfilePicture(Uint8List imageBytes) async {
    if (!isLoggedIn) throw Exception('Must be logged in');

    final path = '${currentUserId!}.jpg';

    await _client.storage.from('avatars').uploadBinary(
      path,
      imageBytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
    );

    final publicUrl = _client.storage.from('avatars').getPublicUrl(path);

    await _client
        .from('users')
        .update({'profile_pic': publicUrl})
        .eq('id', currentUserId!);

    return publicUrl;
  }

  Future<void> deleteFoundItem(String itemId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');
    await _client.from('found_item_pin').delete().eq('id', itemId);
  }

  Future<void> deleteLostItem(String itemId) async {
    if (!isLoggedIn) throw Exception('Must be logged in');
    await _client.from('lost_item_pin').delete().eq('id', itemId);
  }
}
