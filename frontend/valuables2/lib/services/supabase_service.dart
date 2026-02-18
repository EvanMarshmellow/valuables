import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/found_item.dart';
import '../models/lost_item.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  Future<List<FoundItem>> fetchFoundItems() async {
    final response = await _client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => FoundItem.fromJson(item))
        .toList();
  }

  Future<void> addFoundItem(FoundItem item) async {
    await _client.from('found_item_pin').insert(item.toJson());
  }

  Future<List<LostItem>> fetchLostItems() async {
    final response = await _client
        .from('LostItemPIN')
        .select()
        .order('date_posted', ascending: false);

    return (response as List).map((item) => LostItem.fromJson(item)).toList();
  }

  Future<void> addLostItem(LostItem item) async {
    await _client.from('LostItemPIN').insert(item.toJson());
  }

}
