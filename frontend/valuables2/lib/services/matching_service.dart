import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item_match.dart';
import 'image_embedding_service.dart';

/// Combines a rule-based scorer with ML sentence embeddings from
/// HuggingFace's free `sentence-transformers/all-MiniLM-L6-v2` model.
///
/// Scoring breakdown (max 100 pts):
///   30  – Item type exact match
///   0–40 – Semantic similarity via cosine distance of embeddings
///            (falls back to keyword overlap when API unavailable)
///   20/10 – Location proximity via Haversine (<0.5 km / <2 km)
///   10/5  – Date proximity (≤1 day / ≤7 days)
class MatchingService {
  final _client = Supabase.instance.client;

  // Cache embeddings by text to avoid redundant API calls in one session.
  final Map<String, List<double>> _embeddingCache = {};

  static const _hfUrl =
      'https://api-inference.huggingface.co/pipeline/feature-extraction/'
      'sentence-transformers/all-MiniLM-L6-v2';

  // ──────────────────────────────────────────────────────────────────────────
  // Public API
  // ──────────────────────────────────────────────────────────────────────────

  /// Score a specific [lostItem] map against all found items.
  /// Used right after a lost item is submitted.
  Future<List<ItemMatch>> findMatchesForItem(
    Map<String, dynamic> lostItem,
    String currentUserId,
  ) async {
    final foundRes = await _client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(100);

    final foundItems = List<Map<String, dynamic>>.from(foundRes as List);

    // Pre-fetch all embeddings in one batch call.
    await _prefetchEmbeddings([lostItem, ...foundItems]);

    final matches = <ItemMatch>[];
    for (final found in foundItems) {
      if (found['user_id'] == currentUserId) continue;
      final result = await _score(lostItem, found);
      if (result.score >= 40) matches.add(result);
    }

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(5).toList();
  }

  /// Score the current user's lost items against all found items.
  Future<List<ItemMatch>> findMatchesForCurrentUser() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final lostRes = await _client
        .from('lost_item_pin')
        .select()
        .eq('user_id', userId);

    final foundRes = await _client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(100);

    final lostItems = List<Map<String, dynamic>>.from(lostRes as List);
    final foundItems = List<Map<String, dynamic>>.from(foundRes as List);

    if (lostItems.isEmpty || foundItems.isEmpty) return [];

    // Pre-fetch embeddings for all unique texts in one batch.
    await _prefetchEmbeddings([...lostItems, ...foundItems]);

    final matches = <ItemMatch>[];
    for (final lost in lostItems) {
      for (final found in foundItems) {
        if (found['user_id'] == userId) continue;
        final result = await _score(lost, found);
        if (result.score >= 20) matches.add(result);
      }
    }

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(5).toList();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Scoring
  // ──────────────────────────────────────────────────────────────────────────

  Future<ItemMatch> _score(
    Map<String, dynamic> lost,
    Map<String, dynamic> found,
  ) async {
    int score = 0;
    final reasons = <String>[];

    // ── 1. Item type exact match (30 pts) ────────────────────────────────
    final lostType = (lost['item_type'] as String? ?? '').toLowerCase().trim();
    final foundType =
        (found['item_type'] as String? ?? '').toLowerCase().trim();
    if (lostType.isNotEmpty && lostType == foundType) {
      score += 30;
      reasons.add('Same type');
    }

    // ── 2. Semantic similarity via ML embeddings (0–40 pts) ───────────────
    final mlPts = await _semanticScore(lost, found);
    if (mlPts > 0) {
      score += mlPts;
      reasons.add(mlPts >= 30 ? 'Strong description match' : 'Description match');
    }

    // ── 3. Image similarity via CLIP embeddings (0–20 pts) ────────────────
    // Only runs if the lost item poster uploaded a photo. If they didn't,
    // skip entirely — we don't penalise found items that have photos.
    final lostEmb = ImageEmbeddingService.fromJson(lost['image_embedding']);
    if (lostEmb != null) {
      final foundEmb = ImageEmbeddingService.fromJson(found['image_embedding']);
      if (foundEmb != null) {
        final sim = ImageEmbeddingService.cosineSimilarity(lostEmb, foundEmb);
        final imgPts = ImageEmbeddingService.similarityToPoints(sim);
        if (imgPts > 0) {
          score += imgPts;
          reasons.add(imgPts >= 15 ? 'Photos look very similar' : 'Photos look similar');
        }
      }
      // If found item has no photo, image signal is simply skipped.
    }

    // ── 5. Location proximity (20 / 10 pts) ──────────────────────────────
    final lostLat = (lost['x_coord'] as num?)?.toDouble();
    final lostLng = (lost['y_coord'] as num?)?.toDouble();
    final foundLat = (found['x_coord'] as num?)?.toDouble();
    final foundLng = (found['y_coord'] as num?)?.toDouble();

    if (lostLat != null &&
        lostLng != null &&
        foundLat != null &&
        foundLng != null) {
      final dist = _haversineKm(lostLat, lostLng, foundLat, foundLng);
      if (dist < 0.5) {
        score += 20;
        reasons.add('Very close');
      } else if (dist < 2.0) {
        score += 10;
        reasons.add('Nearby');
      }
    }

    // ── 6. Date proximity (10 / 5 pts) ───────────────────────────────────
    final lostDate = DateTime.tryParse(lost['date_lost'] as String? ?? '');
    final foundDate = DateTime.tryParse(found['date_found'] as String? ?? '');
    if (lostDate != null && foundDate != null) {
      final diff = foundDate.difference(lostDate).inDays.abs();
      if (diff <= 1) {
        score += 10;
        reasons.add('Same day');
      } else if (diff <= 7) {
        score += 5;
        reasons.add('Same week');
      }
    }

    return ItemMatch(
      lostItem: lost,
      foundItem: found,
      score: score.clamp(0, 100),
      reason: reasons.isEmpty ? 'Possible match' : reasons.join(' · '),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // ML Embeddings
  // ──────────────────────────────────────────────────────────────────────────

  /// Builds the text fed into the embedding model for one item.
  String _itemText(Map<String, dynamic> item) {
    final type = item['item_type'] as String? ?? '';
    final desc = item['item_description'] as String? ?? '';
    return '$type. $desc'.trim();
  }

  /// Batch-fetches embeddings for all items whose text isn't cached yet.
  /// Sends one HTTP request for all uncached texts to minimise latency.
  Future<void> _prefetchEmbeddings(List<Map<String, dynamic>> items) async {
    final uncached = items
        .map(_itemText)
        .where((t) => t.isNotEmpty && !_embeddingCache.containsKey(t))
        .toSet()
        .toList();

    if (uncached.isEmpty) return;

    try {
      final res = await http
          .post(
            Uri.parse(_hfUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'inputs': uncached}),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        for (int i = 0; i < uncached.length && i < data.length; i++) {
          final vec = (data[i] as List)
              .map<double>((v) => (v as num).toDouble())
              .toList();
          _embeddingCache[uncached[i]] = vec;
        }
      }
      // On 503 (model loading) or any other error, fall through silently —
      // _semanticScore will fall back to keyword overlap.
    } catch (_) {
      // Network error — fall back to keyword overlap below.
    }
  }

  /// Returns 0–40 pts based on cosine similarity of the two items' embeddings.
  /// Falls back to keyword-overlap scoring when embeddings aren't available.
  Future<int> _semanticScore(
    Map<String, dynamic> lost,
    Map<String, dynamic> found,
  ) async {
    final lostText = _itemText(lost);
    final foundText = _itemText(found);

    final lostEmb = _embeddingCache[lostText];
    final foundEmb = _embeddingCache[foundText];

    if (lostEmb != null && foundEmb != null) {
      // ML path: cosine similarity → points
      final sim = _cosineSimilarity(lostEmb, foundEmb);
      if (sim >= 0.80) return 40;
      if (sim >= 0.65) return 30;
      if (sim >= 0.50) return 20;
      if (sim >= 0.35) return 10;
      return 0;
    }

    // Fallback: keyword overlap (up to 30 pts)
    final lostWords = _keywords(lost['item_description']);
    final foundWords = _keywords(found['item_description']);
    final overlap = lostWords.intersection(foundWords).length;
    return min(overlap * 5, 30);
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0, normA = 0, normB = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (sqrt(normA) * sqrt(normB));
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Utilities
  // ──────────────────────────────────────────────────────────────────────────

  Set<String> _keywords(dynamic text) {
    if (text == null) return {};
    const stopWords = {'a', 'an', 'the', 'it', 'is', 'in', 'on', 'at', 'i', 'my'};
    return (text as String)
        .toLowerCase()
        .split(RegExp(r'\W+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toSet();
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(lat1)) * cos(_rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _rad(double deg) => deg * pi / 180;
}
