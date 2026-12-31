import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/config/app_release_config.dart';

void main() {
  test('AppReleaseConfig.safeHttpsUrl allows https only and blocks unsafe schemes', () {
    expect(
      AppReleaseConfig.safeHttpsUrl('https://wesal-mosques.web.app/#download'),
      'https://wesal-mosques.web.app/#download',
    );
    expect(AppReleaseConfig.safeHttpsUrl('http://insecure.example.com'), isNull);
    expect(AppReleaseConfig.safeHttpsUrl('javascript:alert(1)'), isNull);
    expect(AppReleaseConfig.safeHttpsUrl('  '), isNull);
  });

  test('AppUpdateInfo.fromMap parses safely and compares build numbers', () {
    final info = AppUpdateInfo.fromMap({
      'enabled': true,
      'latestVersion': '1.0.1',
      'latestBuild': 2,
      'notes': 'ميزات جديدة وتحسينات',
      'downloadUrl': 'http://evil.example.com',
      'forceUpdate': false,
    });
    expect(info.enabled, isTrue);
    expect(info.latestVersion, '1.0.1');
    expect(info.isNewerThan(1), isTrue);
    expect(info.isNewerThan(2), isFalse);
    expect(info.downloadUrl, AppReleaseConfig.defaultDownloadUrl);
  });
}
