import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../data/providers/product_api_provider.dart';
import '../../data/repositories/product_repository.dart';
import '../../modules/cart/controllers/cart_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CartController>(CartController(), permanent: true);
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
