import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'app/core/storage/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync<PreferencesService>(
    () => PreferencesService().init(),
    permanent: true,
  );

  runApp(const MiniShopApp());
}
