import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(Map<String, dynamic> userJson);
  Future<Map<String, dynamic>?> getCachedUser();
  Future<void> clearCache();
  Future<void> setOnboardingComplete();
  Future<bool> isOnboardingComplete();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _cachedUserKey = 'CACHED_USER';
  static const String _onboardingKey = 'ONBOARDING_COMPLETE';

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheUser(Map<String, dynamic> userJson) async {
    final userString = json.encode(userJson);
    await sharedPreferences.setString(_cachedUserKey, userString);
  }

  @override
  Future<Map<String, dynamic>?> getCachedUser() async {
    final userString = sharedPreferences.getString(_cachedUserKey);
    if (userString != null) {
      return json.decode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(_cachedUserKey);
  }

  @override
  Future<void> setOnboardingComplete() async {
    await sharedPreferences.setBool(_onboardingKey, true);
  }

  @override
  Future<bool> isOnboardingComplete() async {
    return sharedPreferences.getBool(_onboardingKey) ?? false;
  }
}
