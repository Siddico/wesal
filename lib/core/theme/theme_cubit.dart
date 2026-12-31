import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and manages Light / Dark / System theme mode.
class ThemeCubit extends Cubit<ThemeMode> {
  static const String _prefKey = 'WASSAL_THEME_MODE';
  final SharedPreferences prefs;

  ThemeCubit({required this.prefs}) : super(_readInitial(prefs));

  static ThemeMode _readInitial(SharedPreferences prefs) {
    final stored = prefs.getString(_prefKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_prefKey, value);
  }

  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final next =
        currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
