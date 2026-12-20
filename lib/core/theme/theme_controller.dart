import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/providers/local_storage_provider.dart';

class ThemeController extends GetxController {
  ThemeController(this._storage);

  static const String _themeKey = 'app_theme_mode';
  static const String _lightValue = 'light';
  static const String _darkValue = 'dark';

  final LocalStorageProvider _storage;

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    _restoreTheme();
  }

  void _restoreTheme() {
    final storedTheme = _storage.getString(_themeKey);
    themeMode.value =
        storedTheme == _darkValue ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    final nextMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    themeMode.value = nextMode;
    unawaited(_persistTheme(nextMode));
  }

  Future<void> _persistTheme(ThemeMode mode) async {
    try {
      await _storage.setString(
        _themeKey,
        mode == ThemeMode.dark ? _darkValue : _lightValue,
      );
    } catch (_) {
      // Keep the selected theme for the current session.
    }
  }
}
