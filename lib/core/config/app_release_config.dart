export 'package:wassal/core/config/app_update_info.dart';

/// Current installed app version synced with `pubspec.yaml` (`version: 1.0.6+7`).
/// Remember to bump both values before tagging a new release (e.g. `1.0.7+8`).
class AppReleaseConfig {
  static const String currentVersionName = '1.0.6';
  static const int currentBuildNumber = 7;
  static const String defaultDownloadUrl = 'https://wesal-mosques.web.app/#download';
  static const String collection = 'settings';
  static const String documentId = 'app_update';
  static const String dismissedBuildKey = 'WASSAL_DISMISSED_UPDATE_BUILD';

  static final RegExp _semVerRegex = RegExp(r'^\d+\.\d+\.\d+$');

  static bool isValidVersionName(String raw) => _semVerRegex.hasMatch(raw.trim());

  static bool isDirectApkUrl(String? raw) =>
      (raw ?? '').trim().toLowerCase().contains('.apk');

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
    required String rawAndroidUrl,
    String rawIosUrl = '',
  }) {
    if (enabled) {
      if (!isValidVersionName(version)) return 'أدخل رقم إصدار صحيح مثل 1.0.2';
      if (compareVersionNames(version, currentVersionName) <= 0) {
        return 'يجب رفع رقم الإصدار أعلى من $currentVersionName';
      }
      if (buildNum == null || buildNum <= currentBuildNumber) {
        return 'يجب رفع رقم البناء أعلى من $currentBuildNumber';
      }
    }
    if (rawAndroidUrl.trim().isNotEmpty && safeHttpsUrl(rawAndroidUrl) == null) {
      return 'رابط Android يجب أن يبدأ بـ https://';
    }
    final iosTrimmed = rawIosUrl.trim();
    if (iosTrimmed.isNotEmpty) {
      if (safeHttpsUrl(iosTrimmed) == null) {
        return 'رابط iOS يجب أن يبدأ بـ https://';
      }
      if (isDirectApkUrl(iosTrimmed)) {
        return 'لا يمكن وضع رابط APK في خانة iOS';
      }
    }
    return null;
  }
}
