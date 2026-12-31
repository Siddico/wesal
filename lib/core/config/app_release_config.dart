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

  static final RegExp _semVerRegex = RegExp(r'^\d+\.\d+\.\d+$');

  static bool isValidVersionName(String raw) => _semVerRegex.hasMatch(raw.trim());

  /// Compares two `major.minor.patch` strings. Returns >0 if [a] > [b], <0 if [a] < [b], 0 if equal.
  static int compareVersionNames(String a, String b) {
    final pa = a.trim().split('.').map(int.tryParse).toList();
    final pb = b.trim().split('.').map(int.tryParse).toList();
    if (pa.length != 3 || pb.length != 3 || pa.contains(null) || pb.contains(null)) {
      return 0;
    }
    for (var i = 0; i < 3; i++) {
      final diff = pa[i]! - pb[i]!;
      if (diff != 0) return diff;
    }
    return 0;
  }

  static String? safeHttpsUrl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri.toString();
  }

  /// Validates admin input before publishing to `settings/app_update`.
  /// Returns an Arabic error string on failure, or `null` when valid.
  static String? validateUpdateInput({
    required bool enabled,
    required String version,
    required int? buildNum,
    required String rawUrl,
  }) {
    if (enabled) {
      if (!isValidVersionName(version)) {
        return 'أدخل رقم إصدار صحيح مثل 1.0.1';
      }
      if (compareVersionNames(version, currentVersionName) <= 0) {
        return 'يجب رفع رقم الإصدار أعلى من $currentVersionName';
      }
      if (buildNum == null || buildNum <= currentBuildNumber) {
        return 'يجب رفع رقم البناء أعلى من $currentBuildNumber';
      }
    }
    if (safeHttpsUrl(rawUrl) == null) {
      return 'رابط التحميل يجب أن يبدأ بـ https://';
    }
    return null;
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

  /// Update is only treated as newer when BOTH SemVer AND build number strictly increase.
  bool isNewerThan({
    required String installedVersion,
    required int installedBuild,
  }) =>
      AppReleaseConfig.isValidVersionName(latestVersion) &&
      latestBuild > installedBuild &&
      AppReleaseConfig.compareVersionNames(latestVersion, installedVersion) > 0;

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
