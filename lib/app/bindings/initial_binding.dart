import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../data/providers/product_api_provider.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DioClient>(DioClient.new, fenix: true);
    Get.lazyPut<ProductApiProvider>(
      () => ProductApiProvider(Get.find<DioClient>()),
      fenix: true,
    );
  }
}
