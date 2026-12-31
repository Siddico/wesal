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

  test('AppReleaseConfig validates and compares semantic versions properly', () {
    expect(AppReleaseConfig.isValidVersionName('1.0.1'), isTrue);
    expect(AppReleaseConfig.isValidVersionName('1.0'), isFalse);
    expect(AppReleaseConfig.isValidVersionName('v1.0.1'), isFalse);
    expect(AppReleaseConfig.compareVersionNames('1.0.1', '1.0.0'), greaterThan(0));
    expect(AppReleaseConfig.compareVersionNames('1.0.10', '1.0.2'), greaterThan(0));
    expect(AppReleaseConfig.compareVersionNames('1.0.0', '1.0.0'), 0);
    expect(AppReleaseConfig.compareVersionNames('0.9.9', '1.0.0'), lessThan(0));
  });

  test('AppUpdateInfo.fromMap requires BOTH higher version AND higher build', () {
    final validBump = AppUpdateInfo.fromMap({
      'enabled': true,
      'latestVersion': '1.0.1',
      'latestBuild': 2,
      'notes': 'ميزات جديدة وتحسينات',
      'downloadUrl': 'http://evil.example.com',
      'forceUpdate': false,
    });
    expect(validBump.enabled, isTrue);
    expect(validBump.latestVersion, '1.0.1');
    expect(validBump.isNewerThan(installedVersion: '1.0.0', installedBuild: 1), isTrue);
    expect(validBump.isNewerThan(installedVersion: '1.0.1', installedBuild: 1), isFalse);
    expect(validBump.isNewerThan(installedVersion: '1.0.0', installedBuild: 2), isFalse);
    expect(validBump.downloadUrl, AppReleaseConfig.defaultDownloadUrl);

    final sameVersionHigherBuild = AppUpdateInfo.fromMap({
      'enabled': true,
      'latestVersion': '1.0.0',
      'latestBuild': 2,
      'notes': '',
      'downloadUrl': AppReleaseConfig.defaultDownloadUrl,
      'forceUpdate': false,
    });
    expect(
      sameVersionHigherBuild.isNewerThan(installedVersion: '1.0.0', installedBuild: 1),
      isFalse,
    );
  });

  test('validateUpdateInput blocks publishing without bumping both version and build', () {
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.0',
        buildNum: 2,
        rawUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNotNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.1',
        buildNum: 1,
        rawUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNotNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.1',
        buildNum: 2,
        rawUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: false,
        version: '',
        buildNum: null,
        rawUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNull,
    );
  });
}
