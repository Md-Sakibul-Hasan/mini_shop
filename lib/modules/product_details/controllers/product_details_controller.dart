import 'dart:async';

import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/utils/error_helpers.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

class ProductDetailsController extends GetxController {
  ProductDetailsController(this._repository, this._connectivity);

  final ProductRepository _repository;
  final ConnectivityService _connectivity;

  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxBool offlineError = false.obs;

  int? _productId;
  StreamSubscription<bool>? _connectivitySubscription;

  @override
  void onInit() {
    super.onInit();
    _productId = _resolveProductId();
    product.value = _resolveInitialProduct();
    _connectivitySubscription = _connectivity.isConnected.listen((connected) {
      if (isClosed || !connected) return;
      if (errorMessage.value != null &&
          product.value == null &&
          !isLoading.value) {
        fetchProduct();
      }
    });
    fetchProduct();
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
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
    offlineError.value = false;

    try {
      final result = await _repository.getProductDetails(id);
      if (isClosed) return;
      product.value = result;
    } on ApiException catch (exception) {
      if (isClosed) return;
      errorMessage.value = userFriendlyErrorMessage(exception);
      offlineError.value = isOfflineError(exception);
    } catch (error) {
      if (isClosed) return;
      errorMessage.value = userFriendlyErrorMessage(error);
      offlineError.value = false;
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  Future<void> retry() => fetchProduct();

  ProductModel? _resolveInitialProduct() {
    final arguments = Get.arguments;
    if (arguments is ProductModel) return arguments;
    if (arguments is Map) {
      final product = arguments['product'];
      if (product is ProductModel) return product;
    }
    return null;
  }

  int? _resolveProductId() {
    final parameter = Get.parameters['id'];
    if (parameter != null && parameter.trim().isNotEmpty) {
      return _parseId(parameter);
    }

    final arguments = Get.arguments;
    if (arguments is ProductModel) {
      return arguments.id > 0 ? arguments.id : null;
    }
    if (arguments is int) {
      return arguments > 0 ? arguments : null;
    }
    if (arguments is String) {
      return _parseId(arguments);
    }
    if (arguments is Map) {
      final product = arguments['product'];
      if (product is ProductModel && product.id > 0) {
        return product.id;
      }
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
