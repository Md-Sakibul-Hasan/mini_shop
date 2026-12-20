import 'package:get/get.dart';

import '../../../data/providers/local_storage_provider.dart';
import '../controllers/cart_controller.dart';
import '../services/cart_storage_service.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<CartController>()) return;

    final storage = Get.isRegistered<CartStorageService>()
        ? Get.find<CartStorageService>()
        : Get.put<CartStorageService>(
            CartStorageService(Get.find<LocalStorageProvider>()),
            permanent: true,
          );

    final controller = Get.put<CartController>(
      CartController(storage),
      permanent: true,
    );
    controller.restoreCart();
  }
}
