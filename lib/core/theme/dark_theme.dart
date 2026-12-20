import 'package:flutter/material.dart';

import 'app_theme.dart';

abstract final class DarkTheme {
  static final ThemeData theme = AppTheme.buildTheme(
    colorScheme: AppTheme.darkColorScheme,
  );
}
