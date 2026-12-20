import 'package:flutter/material.dart';

import 'app_theme.dart';

abstract final class LightTheme {
  static final ThemeData theme = AppTheme.buildTheme(
    colorScheme: AppTheme.lightColorScheme,
  );
}
