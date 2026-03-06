import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

/// Wraps HuggingFace's free CLIP (openai/clip-vit-base-patch32) model.
///
/// CLIP converts an image into a 512-dimensional embedding vector.
/// Two photos of the same item will have a high cosine similarity (close to 1),
/// while photos of different items will be closer to 0.
class ImageEmbeddingService {
  static const _clipUrl =
      'https://api-inference.huggingface.co/pipeline/feature-extraction/'
      'openai/clip-vit-base-patch32';

  // ──────────────────────────────────────────────────────────────────────────
  // Embedding generation
  // ──────────────────────────────────────────────────────────────────────────

  /// Sends [image] bytes to HuggingFace CLIP and returns a 512-dim vector.
  /// Returns null when the API is unavailable or the request fails.
  static Future<List<double>?> getEmbedding(File image) async {
    try {
      final bytes = await image.readAsBytes();
      final res = await http
          .post(
            Uri.parse(_clipUrl),
            headers: {'Content-Type': 'application/octet-stream'},
            body: bytes,
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // Response shape: [[float, float, ...]] — one embedding per image sent.
        List<dynamic> vec;
        if (data is List && data.isNotEmpty && data[0] is List) {
          vec = data[0] as List;
        } else if (data is List) {
          vec = data;
        } else {
          return null;
        }
        return vec.map<double>((v) => (v as num).toDouble()).toList();
      }
    } catch (_) {
      // Network error, timeout, or model loading (503) — fail silently.
    }
    return null;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Similarity
  // ──────────────────────────────────────────────────────────────────────────

  /// Cosine similarity between two 512-dim CLIP embeddings (range: -1 to 1).
  /// Values above ~0.85 indicate very similar images.
  static double cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0, normA = 0, normB = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (sqrt(normA) * sqrt(normB));
  }

  /// Converts 0–1 cosine similarity to 0–20 match points.
  static int similarityToPoints(double sim) {
    if (sim >= 0.85) return 20;
    if (sim >= 0.70) return 15;
    if (sim >= 0.55) return 10;
    if (sim >= 0.40) return 5;
    return 0;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Serialization helpers
  // ──────────────────────────────────────────────────────────────────────────

  /// Deserializes a JSONB array stored in Supabase back to a double list.
  static List<double>? fromJson(dynamic raw) {
    if (raw == null) return null;
    try {
      return (raw as List).map<double>((v) => (v as num).toDouble()).toList();
    } catch (_) {
      return null;
    }
  }
}
