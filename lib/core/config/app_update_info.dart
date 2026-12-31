import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wassal/core/config/app_release_config.dart';

/// Parsed payload from Firestore `settings/app_update` supporting separate store URLs.
class AppUpdateInfo {
  final bool enabled;
  final String latestVersion;
  final int latestBuild;
  final String notes;
  final String downloadUrl;
  final String androidUrl;
  final String iosUrl;
  final bool forceUpdate;

  const AppUpdateInfo({
    required this.enabled,
    required this.latestVersion,
    required this.latestBuild,
    required this.notes,
    required this.downloadUrl,
    required this.androidUrl,
    required this.iosUrl,
    required this.forceUpdate,
  });

  /// Update is only treated as newer when BOTH SemVer AND build number strictly increase.
  bool isNewerThan({
    required String installedVersion,
    required int installedBuild,
  }) =>
      AppReleaseConfig.isValidVersionName(latestVersion) &&
      latestBuild > installedBuild &&
      AppReleaseConfig.compareVersionNames(latestVersion, installedVersion) > 0;

  /// Picks the right store/download URL for the active platform.
  /// Never returns a direct `.apk` link on iOS to stay compliant with App Store rules.
  String urlForPlatform(TargetPlatform platform) {
    if (platform == TargetPlatform.iOS) {
      final ios = AppReleaseConfig.safeHttpsUrl(iosUrl);
      if (ios != null && !AppReleaseConfig.isDirectApkUrl(ios)) return ios;
      final legacy = AppReleaseConfig.safeHttpsUrl(downloadUrl);
      if (legacy != null && !AppReleaseConfig.isDirectApkUrl(legacy)) return legacy;
      return AppReleaseConfig.defaultDownloadUrl;
    }
    return AppReleaseConfig.safeHttpsUrl(androidUrl) ??
        AppReleaseConfig.safeHttpsUrl(downloadUrl) ??
        AppReleaseConfig.defaultDownloadUrl;
  }

  factory AppUpdateInfo.fromMap(Map<String, dynamic> map) {
    final legacyUrl = AppReleaseConfig.safeHttpsUrl(map['downloadUrl'] as String?) ??
        AppReleaseConfig.defaultDownloadUrl;
    final parsedAndroid = AppReleaseConfig.safeHttpsUrl(map['androidUrl'] as String?) ?? legacyUrl;
    final rawIos = AppReleaseConfig.safeHttpsUrl(map['iosUrl'] as String?);
    final parsedIos = (rawIos != null && !AppReleaseConfig.isDirectApkUrl(rawIos)) ? rawIos : '';
    final buildRaw = map['latestBuild'];
    final parsedBuild = buildRaw is num
        ? buildRaw.toInt()
        : int.tryParse(buildRaw?.toString() ?? '') ?? AppReleaseConfig.currentBuildNumber;
    return AppUpdateInfo(
      enabled: map['enabled'] == true,
      latestVersion: (map['latestVersion'] as String? ?? AppReleaseConfig.currentVersionName).trim(),
      latestBuild: parsedBuild,
      notes: (map['notes'] as String? ?? '').trim(),
      downloadUrl: legacyUrl,
      androidUrl: parsedAndroid,
      iosUrl: parsedIos,
      forceUpdate: map['forceUpdate'] == true,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    final safeAndroid = AppReleaseConfig.safeHttpsUrl(androidUrl) ??
        AppReleaseConfig.defaultDownloadUrl;
    final safeIosRaw = AppReleaseConfig.safeHttpsUrl(iosUrl);
    final safeIos = (safeIosRaw != null && !AppReleaseConfig.isDirectApkUrl(safeIosRaw))
        ? safeIosRaw
        : '';
    return {
      'enabled': enabled,
      'latestVersion': latestVersion.trim(),
      'latestBuild': latestBuild,
      'notes': notes.trim(),
      'downloadUrl': safeAndroid,
      'androidUrl': safeAndroid,
      'iosUrl': safeIos,
      'forceUpdate': forceUpdate,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
