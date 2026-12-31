import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wassal/core/services/cloudinary_upload_service.dart';

void main() {
  test('isTrustedCloudinaryUrl allows HTTPS res.cloudinary.com for wesal cloud only', () {
    expect(
      CloudinaryUploadService.isTrustedCloudinaryUrl(
        'https://res.cloudinary.com/${CloudinaryUploadService.cloudName}/image/upload/v1/wesal/avatars/a.jpg',
      ),
      isTrue,
    );
    expect(
      CloudinaryUploadService.isTrustedCloudinaryUrl(
        'http://res.cloudinary.com/${CloudinaryUploadService.cloudName}/image/upload/a.jpg',
      ),
      isFalse,
    );
    expect(
      CloudinaryUploadService.isTrustedCloudinaryUrl(
        'https://res.cloudinary.com/other_cloud/image/upload/a.jpg',
      ),
      isFalse,
    );
    expect(
      CloudinaryUploadService.isTrustedCloudinaryUrl('https://evil.example.com/a.jpg'),
      isFalse,
    );
  });

  test('uploadAvatar posts unsigned preset and returns verified secure_url', () async {
    final mockUrl =
        'https://res.cloudinary.com/${CloudinaryUploadService.cloudName}/image/upload/v123/wesal/avatars/u1.jpg';
    final mockClient = MockClient((req) async {
      expect(req.method, 'POST');
      expect(req.url.toString(), CloudinaryUploadService.uploadEndpoint.toString());
      return http.Response(jsonEncode({'secure_url': mockUrl}), 200);
    });

    final result = await CloudinaryUploadService().uploadAvatar(
      Uint8List.fromList([1, 2, 3, 4]),
      client: mockClient,
    );
    expect(result, mockUrl);
  });

  test('uploadAvatar rejects oversized images before making a network call', () async {
    final oversized = Uint8List(CloudinaryUploadService.maxAvatarBytes + 1);
    expect(
      () => CloudinaryUploadService().uploadAvatar(oversized),
      throwsA(isA<Exception>()),
    );
  });
}
