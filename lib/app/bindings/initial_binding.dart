import 'dart:async';

import 'package:get/get.dart';

import '../../core/network/connectivity_service.dart';
import '../../core/network/dio_client.dart';
import '../../data/providers/local_storage_provider.dart';
import '../../data/providers/product_api_provider.dart';
import '../../data/repositories/product_repository.dart';
import '../../modules/cart/controllers/cart_controller.dart';
import '../../modules/cart/services/cart_storage_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final connectivity = Get.put<ConnectivityService>(
      ConnectivityService(),
      permanent: true,
    );
    unawaited(connectivity.init());

    final cartStorage = Get.put<CartStorageService>(
      CartStorageService(Get.find<LocalStorageProvider>()),
      permanent: true,
    );
    final cartController = Get.put<CartController>(
      CartController(cartStorage),
      permanent: true,
    );
    cartController.restoreCart();

    Get.lazyPut<DioClient>(DioClient.new, fenix: true);
    Get.lazyPut<ProductApiProvider>(
      () => ProductApiProvider(Get.find<DioClient>()),
      fenix: true,
    );
    Get.lazyPut<ProductRepository>(
      () => ProductRepository(Get.find<ProductApiProvider>()),
      fenix: true,
    );
  }
}
