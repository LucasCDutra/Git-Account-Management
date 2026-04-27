import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._sharedPreferences) : super(ThemeMode.light) {
    final storedMode = _sharedPreferences.getString(_themeKey);
    if (storedMode == _darkValue) {
      emit(ThemeMode.dark);
    } else {
      emit(ThemeMode.light);
    }
  }

  static const _themeKey = 'theme_mode';
  static const _darkValue = 'dark';
  static const _lightValue = 'light';

  final SharedPreferences _sharedPreferences;

  bool get isDarkMode => state == ThemeMode.dark;

  Future<void> setDarkMode(bool enabled) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    emit(mode);
    await _sharedPreferences.setString(
      _themeKey,
      enabled ? _darkValue : _lightValue,
    );
  }

  Future<void> toggle() => setDarkMode(!isDarkMode);
}
