import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/services/app_update_watcher.dart';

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
    expect(AppReleaseConfig.isValidVersionName('1.0.2'), isTrue);
    expect(AppReleaseConfig.isValidVersionName('1.0'), isFalse);
    expect(AppReleaseConfig.isValidVersionName('v1.0.2'), isFalse);
    expect(AppReleaseConfig.compareVersionNames('1.0.2', '1.0.1'), greaterThan(0));
    expect(AppReleaseConfig.compareVersionNames('1.0.10', '1.0.2'), greaterThan(0));
    expect(AppReleaseConfig.compareVersionNames('1.0.1', '1.0.1'), 0);
    expect(AppReleaseConfig.compareVersionNames('0.9.9', '1.0.0'), lessThan(0));
  });

  test('AppUpdateInfo requires BOTH higher version AND build and isolates iOS from APK links', () {
    final dual = AppUpdateInfo.fromMap({
      'enabled': true,
      'latestVersion': '1.1.0',
      'latestBuild': 5,
      'notes': 'ميزات جديدة وتحسينات',
      'downloadUrl': 'https://github.com/Siddico/wesal/releases/latest/download/wesal-arm64-v8a.apk',
      'androidUrl': 'https://play.google.com/store/apps/details?id=com.wesal.app',
      'iosUrl': 'https://apps.apple.com/app/id123456789',
      'forceUpdate': false,
    });
    expect(dual.isNewerThan(installedVersion: '1.0.1', installedBuild: 2), isTrue);
    expect(dual.isNewerThan(installedVersion: '1.1.0', installedBuild: 2), isFalse);
    expect(dual.isNewerThan(installedVersion: '1.0.1', installedBuild: 5), isFalse);
    expect(
      dual.urlForPlatform(TargetPlatform.android),
      'https://play.google.com/store/apps/details?id=com.wesal.app',
    );
    expect(
      dual.urlForPlatform(TargetPlatform.iOS),
      'https://apps.apple.com/app/id123456789',
    );

    final apkOnly = AppUpdateInfo.fromMap({
      'enabled': true,
      'latestVersion': '1.1.0',
      'latestBuild': 5,
      'downloadUrl': 'https://github.com/Siddico/wesal/releases/latest/download/wesal-arm64-v8a.apk',
      'forceUpdate': false,
    });
    expect(apkOnly.urlForPlatform(TargetPlatform.iOS), AppReleaseConfig.defaultDownloadUrl);
    expect(
      apkOnly.urlForPlatform(TargetPlatform.android),
      'https://github.com/Siddico/wesal/releases/latest/download/wesal-arm64-v8a.apk',
    );
  });

  test('validateUpdateInput blocks invalid bumps and APK URLs on iOS', () {
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.6',
        buildNum: 8,
        rawAndroidUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNotNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.7',
        buildNum: 7,
        rawAndroidUrl: AppReleaseConfig.defaultDownloadUrl,
      ),
      isNotNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.7',
        buildNum: 8,
        rawAndroidUrl: 'https://play.google.com/store/apps/details?id=com.wesal.app',
        rawIosUrl: 'https://example.com/wesal.apk',
      ),
      isNotNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: true,
        version: '1.0.7',
        buildNum: 8,
        rawAndroidUrl: 'https://play.google.com/store/apps/details?id=com.wesal.app',
        rawIosUrl: 'https://apps.apple.com/app/id123456789',
      ),
      isNull,
    );
    expect(
      AppReleaseConfig.validateUpdateInput(
        enabled: false,
        version: '',
        buildNum: null,
        rawAndroidUrl: '',
      ),
      isNull,
    );
  });

  test('AppUpdateWatcher exempts Super Admin from forced and optional update dialogs', () {
    expect(AppUpdateWatcher.isExemptUser('8cvwKNwZroQElQqKxyrMqgRtRv42'), isTrue);
    expect(AppUpdateWatcher.isExemptUser('regular-user-uid'), isFalse);
    expect(AppUpdateWatcher.isExemptUser(null), isFalse);
  });
}
