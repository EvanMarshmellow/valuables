import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/found_item.dart';
import '../models/lost_item.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  Future<List<FoundItem>> fetchFoundItems({int limit = 10}) async {
    final response = await _client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List)
        .map((json) => FoundItem.fromJson(json))
        .toList();
  }

  Future<List<LostItem>> fetchLostItems({int limit = 10}) async {
    final response = await _client .from('lost_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List)
        .map((json) => LostItem.fromJson(json))
        .toList();
  }

  // Future<List<FoundItem>> fetchFoundItems() async {
  //   final response = await _client
  //       .from('FoundItemPIN')
  //       .select()
  //       .order('created_at', ascending: false);

  //   return (response as List)
  //       .map((item) => FoundItem.fromJson(item))
  //       .toList();
  // }

  // Future<void> addFoundItem(FoundItem item) async {
  //   await _client.from('FoundItemPIN').insert(item.toJson());
  // }

  // Future<List<LostItem>> fetchLostItems() async {
  //   final response = await _client
  //       .from('LostItemPIN')
  //       .select()
  //       .order('date_posted', ascending: false);

  //   return (response as List).map((item) => LostItem.fromJson(item)).toList();
  // }

  // Future<void> addLostItem(LostItem item) async {
  //   await _client.from('LostItemPIN').insert(item.toJson());
  // }

}
