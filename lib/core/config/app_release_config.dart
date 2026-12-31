import 'package:cloud_firestore/cloud_firestore.dart';

/// Current installed app version synced with `pubspec.yaml` (`version: 1.0.0+1`).
/// Remember to bump both values before tagging a new release (e.g. `1.0.1+2`).
class AppReleaseConfig {
  static const String currentVersionName = '1.0.0';
  static const int currentBuildNumber = 1;
  static const String defaultDownloadUrl = 'https://wesal-mosques.web.app/#download';
  static const String collection = 'settings';
  static const String documentId = 'app_update';
  static const String dismissedBuildKey = 'WASSAL_DISMISSED_UPDATE_BUILD';

  static String? safeHttpsUrl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri.toString();
  }
}

class AppUpdateInfo {
  final bool enabled;
  final String latestVersion;
  final int latestBuild;
  final String notes;
  final String downloadUrl;
  final bool forceUpdate;

  const AppUpdateInfo({
    required this.enabled,
    required this.latestVersion,
    required this.latestBuild,
    required this.notes,
    required this.downloadUrl,
    required this.forceUpdate,
  });

  bool isNewerThan(int installedBuild) => latestBuild > installedBuild;

  factory AppUpdateInfo.fromMap(Map<String, dynamic> map) {
    final safeUrl = AppReleaseConfig.safeHttpsUrl(map['downloadUrl'] as String?) ??
        AppReleaseConfig.defaultDownloadUrl;
    final buildRaw = map['latestBuild'];
    final parsedBuild = buildRaw is num
        ? buildRaw.toInt()
        : int.tryParse(buildRaw?.toString() ?? '') ?? AppReleaseConfig.currentBuildNumber;
    return AppUpdateInfo(
      enabled: map['enabled'] == true,
      latestVersion: (map['latestVersion'] as String? ?? AppReleaseConfig.currentVersionName).trim(),
      latestBuild: parsedBuild,
      notes: (map['notes'] as String? ?? '').trim(),
      downloadUrl: safeUrl,
      forceUpdate: map['forceUpdate'] == true,
    );
  }

  Map<String, dynamic> toFirestoreMap() => {
        'enabled': enabled,
        'latestVersion': latestVersion.trim(),
        'latestBuild': latestBuild,
        'notes': notes.trim(),
        'downloadUrl': AppReleaseConfig.safeHttpsUrl(downloadUrl) ??
            AppReleaseConfig.defaultDownloadUrl,
        'forceUpdate': forceUpdate,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
