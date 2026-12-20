import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

class ProductDetailsController extends GetxController {
  ProductDetailsController(this._repository);

  final ProductRepository _repository;

  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  int? _productId;

  @override
  void onInit() {
    super.onInit();
    _productId = _resolveProductId();
    fetchProduct();
  }

  Future<void> fetchProduct() async {
    final id = _productId;
    if (id == null) {
      errorMessage.value = 'Invalid product ID.';
      return;
    }
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _repository.getProductDetails(id);
      if (isClosed) return;
      product.value = result;
    } on ApiException catch (exception) {
      if (isClosed) return;
      errorMessage.value = exception.message;
    } catch (_) {
      if (isClosed) return;
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  Future<void> retry() => fetchProduct();

  int? _resolveProductId() {
    final parameter = Get.parameters['id'];
    if (parameter != null && parameter.trim().isNotEmpty) {
      return _parseId(parameter);
    }

    final arguments = Get.arguments;
    if (arguments is int) {
      return arguments > 0 ? arguments : null;
    }
    if (arguments is String) {
      return _parseId(arguments);
    }
    if (arguments is Map) {
      return _parseId(arguments['id']);
    }
    return null;
  }

  int? _parseId(dynamic value) {
    final parsed = switch (value) {
      int id => id,
      String text => int.tryParse(text.trim()),
      _ => null,
    };
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }
}
