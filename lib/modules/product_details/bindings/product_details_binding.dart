import 'package:get/get.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../data/repositories/product_repository.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductDetailsController>(
      () => ProductDetailsController(
        Get.find<ProductRepository>(),
        Get.find<ConnectivityService>(),
      ),
    );
  }
}
