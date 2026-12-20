import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'data/providers/local_storage_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync<LocalStorageProvider>(
    () => LocalStorageProvider().init(),
    permanent: true,
  );

  runApp(const MiniShopApp());
}
