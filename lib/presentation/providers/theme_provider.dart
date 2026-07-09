import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hostel_os/core/theme/app_theme.dart';

const _kThemeId   = 'hostelOS_themeId';
const _kThemeMode = 'hostelOS_themeMode';

class ThemeState {
  final String paletteId;
  final ThemeMode mode;

  const ThemeState({this.paletteId = 'blue', this.mode = ThemeMode.system});

  AppThemePalette get palette => paletteById(paletteId);
  ThemeData get lightTheme => AppTheme.build(palette.light, Brightness.light);
  ThemeData get darkTheme  => AppTheme.build(palette.dark,  Brightness.dark);

  ThemeState copyWith({String? paletteId, ThemeMode? mode}) =>
      ThemeState(paletteId: paletteId ?? this.paletteId, mode: mode ?? this.mode);
}

class ThemeNotifier extends AsyncNotifier<ThemeState> {
  late SharedPreferences _prefs;

  @override
  Future<ThemeState> build() async {
    _prefs = await SharedPreferences.getInstance();
    return ThemeState(
      paletteId: _prefs.getString(_kThemeId) ?? 'blue',
      mode: _fromStr(_prefs.getString(_kThemeMode) ?? 'system'),
    );
  }

  Future<void> setPalette(String id) async {
    final next = (state.valueOrNull ?? const ThemeState()).copyWith(paletteId: id);
    state = AsyncData(next);
    await _prefs.setString(_kThemeId, id);
  }

  Future<void> setMode(ThemeMode mode) async {
    final next = (state.valueOrNull ?? const ThemeState()).copyWith(mode: mode);
    state = AsyncData(next);
    await _prefs.setString(_kThemeMode, _toStr(mode));
  }

  void toggleDarkLight() {
    final cur = state.valueOrNull?.mode ?? ThemeMode.system;
    setMode(cur == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  static ThemeMode _fromStr(String s) => switch (s) {
    'light' => ThemeMode.light,
    'dark'  => ThemeMode.dark,
    _       => ThemeMode.system,
  };

  static String _toStr(ThemeMode m) => switch (m) {
    ThemeMode.light  => 'light',
    ThemeMode.dark   => 'dark',
    _                => 'system',
  };
}

final themeProvider =
    AsyncNotifierProvider<ThemeNotifier, ThemeState>(ThemeNotifier.new);
