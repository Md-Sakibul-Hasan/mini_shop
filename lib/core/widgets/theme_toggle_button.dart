import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/theme_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();

    return Obx(() {
      final isDarkMode = controller.isDarkMode;
      return IconButton(
        onPressed: controller.toggleTheme,
        tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
        icon: Icon(
          isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        ),
      );
    });
  }
}
