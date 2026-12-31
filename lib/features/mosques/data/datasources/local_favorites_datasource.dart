import 'package:shared_preferences/shared_preferences.dart';

/// Stores Guest favorite mosque IDs locally on the device so visitors can
/// bookmark mosques immediately without a login wall. Automatically merged
/// into the user's cloud favorites after signing in.
class LocalFavoritesDataSource {
  static const String _key = 'WASSAL_LOCAL_SAVED_MOSQUES';
  final SharedPreferences prefs;

  LocalFavoritesDataSource({required this.prefs});

  List<String> getSavedIds() {
    return List<String>.from(prefs.getStringList(_key) ?? const []);
  }

  bool isSaved(String mosqueId) {
    return (prefs.getStringList(_key) ?? const []).contains(mosqueId);
  }

  Future<bool> toggleSaved(String mosqueId) async {
    final ids = List<String>.from(prefs.getStringList(_key) ?? const []);
    final nowSaved = !ids.contains(mosqueId);
    if (nowSaved) {
      ids.insert(0, mosqueId);
    } else {
      ids.remove(mosqueId);
    }
    await prefs.setStringList(_key, ids);
    return nowSaved;
  }

  Future<void> clear() async {
    await prefs.remove(_key);
  }
}
