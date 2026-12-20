import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'core/theme/theme_controller.dart';
import 'data/providers/local_storage_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await Get.putAsync<LocalStorageProvider>(
    () => LocalStorageProvider().init(),
    permanent: true,
  );

  Get.put<ThemeController>(
    ThemeController(storage),
    permanent: true,
  );

  runApp(const MiniShopApp());
}
