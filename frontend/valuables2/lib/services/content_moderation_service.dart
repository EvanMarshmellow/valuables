import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ModerationResult {
  final bool isApproved;
  final String? reason;

  const ModerationResult({required this.isApproved, this.reason});
}

class ContentModerationService {
  /// Checks an image file for inappropriate content using the Sightengine API.
  /// Returns [ModerationResult.isApproved] = true if safe, false if flagged.
  /// Fails open (approved) if the API is not configured or unreachable.
  Future<ModerationResult> checkImage(File imageFile) async {
    final apiUser = dotenv.maybeGet('SIGHTENGINE_API_USER');
    final apiSecret = dotenv.maybeGet('SIGHTENGINE_API_SECRET');

    // If API keys not configured, allow the image through
    if (apiUser == null || apiUser.isEmpty ||
        apiSecret == null || apiSecret.isEmpty) {
      debugPrint('ContentModerationService: API keys not set, skipping check');
      return const ModerationResult(isApproved: true);
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.sightengine.com/1.0/check.json'),
      );

      request.fields['models'] = 'nudity-2.0,gore,weapon,recreational_drug';
      request.fields['api_user'] = apiUser;
      request.fields['api_secret'] = apiSecret;
      request.files.add(
        await http.MultipartFile.fromPath('media', imageFile.path),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 10),
      );
      final body = await response.stream.bytesToString();
      final json = jsonDecode(body) as Map<String, dynamic>;

      if (json['status'] != 'success') {
        debugPrint('ContentModerationService: API error — $body');
        return const ModerationResult(isApproved: true); // fail open
      }

      return _evaluate(json);
    } catch (e) {
      debugPrint('ContentModerationService: exception — $e');
      return const ModerationResult(isApproved: true); // fail open
    }
  }

  ModerationResult _evaluate(Map<String, dynamic> json) {
    const threshold = 0.5;

    // Nudity
    final nudity = json['nudity'] as Map<String, dynamic>?;
    if (nudity != null) {
      final sexual = (nudity['sexual_activity'] as num?)?.toDouble() ?? 0.0;
      final exposed = (nudity['sexual_display'] as num?)?.toDouble() ?? 0.0;
      if (sexual > threshold || exposed > threshold) {
        return const ModerationResult(
          isApproved: false,
          reason: 'Image cannot be uploaded due to sexually explicit content.',
        );
      }
    }

    // Gore / Violence
    final gore = json['gore'] as Map<String, dynamic>?;
    if (gore != null) {
      final goreScore = (gore['prob'] as num?)?.toDouble() ?? 0.0;
      if (goreScore > threshold) {
        return const ModerationResult(
          isApproved: false,
          reason: 'Image cannot be uploaded due to graphic violent content.',
        );
      }
    }

    // Weapon
    final weapon = json['weapon'] as Map<String, dynamic>?;
    if (weapon != null) {
      final weaponScore = (weapon['prob'] as num?)?.toDouble() ?? 0.0;
      if (weaponScore > threshold) {
        return const ModerationResult(
          isApproved: false,
          reason: 'Image cannot be uploaded due to depiction of weapons.',
        );
      }
    }

    // Drugs
    final drug = json['recreational_drug'] as Map<String, dynamic>?;
    if (drug != null) {
      final drugScore = (drug['prob'] as num?)?.toDouble() ?? 0.0;
      if (drugScore > threshold) {
        return const ModerationResult(
          isApproved: false,
          reason: 'Image cannot be uploaded due to depiction of drug use.',
        );
      }
    }

    return const ModerationResult(isApproved: true);
  }
}
