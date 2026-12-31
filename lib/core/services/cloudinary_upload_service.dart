import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Uploads profile avatars securely to Cloudinary using an **unsigned** upload preset.
/// No API Key or API Secret is ever stored inside the client app.
class CloudinaryUploadService {
  static const String cloudName = 'dcxuoxyh8';
  static const String uploadPreset = 'wesal_avatars';
  static const int maxAvatarBytes = 2 * 1024 * 1024;
  static const Duration timeout = Duration(seconds: 20);

  static Uri get uploadEndpoint =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  /// Verifies that the returned avatar URL is strictly HTTPS on Cloudinary's CDN.
  static bool isTrustedCloudinaryUrl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https') return false;
    return uri.host == 'res.cloudinary.com' &&
        uri.path.startsWith('/$cloudName/');
  }

  Future<String> uploadAvatar(
    Uint8List bytes, {
    String filename = 'avatar.jpg',
    http.Client? client,
  }) async {
    if (bytes.isEmpty) {
      throw Exception('الصورة المختارة فارغة');
    }
    if (bytes.length > maxAvatarBytes) {
      throw Exception('حجم الصورة كبير جداً. الحد الأقصى 2 ميجابايت');
    }

    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final request = http.MultipartRequest('POST', uploadEndpoint)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: filename),
        );

      final streamed = await httpClient.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[Cloudinary] upload failed status=${response.statusCode} body=${response.body}',
          );
        }
        throw Exception('تعذر رفع الصورة حالياً. حاول مرة أخرى.');
      }

      final decoded = jsonDecode(response.body);
      final secureUrl = decoded is Map ? decoded['secure_url'] as String? : null;
      if (!isTrustedCloudinaryUrl(secureUrl)) {
        throw Exception('استجابة غير صالحة من خدمة الصور');
      }
      return secureUrl!;
    } catch (e) {
      if (e is Exception && RegExp(r'[\u0600-\u06FF]').hasMatch(e.toString())) {
        rethrow;
      }
      if (kDebugMode) {
        debugPrint('[Cloudinary] upload error: $e');
      }
      throw Exception('تعذر رفع الصورة. تحقق من اتصالك بالإنترنت وحاول مجدداً.');
    } finally {
      if (ownsClient) httpClient.close();
    }
  }
}
