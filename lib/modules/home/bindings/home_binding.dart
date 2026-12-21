import 'package:get/get.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../data/repositories/product_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<HomeController>()) return;

    Get.put<HomeController>(
      HomeController(
        Get.find<ProductRepository>(),
        Get.find<ConnectivityService>(),
      ),
      permanent: true,
    );
  }
}
