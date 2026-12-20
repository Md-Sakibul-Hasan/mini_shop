import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

class HomeController extends GetxController {
  HomeController(this._repository);

  static const int pageSize = 10;

  final ProductRepository _repository;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString loadMoreError = RxnString();
  final RxInt total = 0.obs;
  final RxInt skip = 0.obs;
  final RxInt limit = pageSize.obs;

  final ScrollController scrollController = ScrollController();

  bool _isRequestInFlight = false;

  bool get hasMore => products.length < total.value;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_handleScroll);
    fetchProducts();
  }

  @override
  void onClose() {
    scrollController.removeListener(_handleScroll);
    scrollController.dispose();
    super.onClose();
  }

  void _handleScroll() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      loadMoreProducts();
    }
  }

  Future<void> fetchProducts({bool reset = true}) async {
    if (_isRequestInFlight) return;
    if (!reset && !hasMore) return;

    if (reset) {
      errorMessage.value = null;
      loadMoreError.value = null;
      skip.value = 0;
      total.value = 0;
      isLoading.value = true;
    } else {
      loadMoreError.value = null;
      isLoadingMore.value = true;
    }

    _isRequestInFlight = true;

    try {
      final response = await _repository.getProducts(
        limit: pageSize,
        skip: reset ? 0 : skip.value,
      );

      if (isClosed) return;

      limit.value = response.limit;
      total.value = response.total;

      if (reset) {
        products.assignAll(response.products);
      } else {
        products.addAll(response.products);
        if (response.products.isEmpty) {
          total.value = products.length;
        }
      }

      skip.value = response.skip + response.products.length;
    } on ApiException catch (exception) {
      if (isClosed) return;

      if (reset) {
        errorMessage.value = exception.message;
      } else {
        loadMoreError.value = exception.message;
      }
    } catch (_) {
      if (isClosed) return;

      const message = 'Something went wrong. Please try again.';
      if (reset) {
        errorMessage.value = message;
      } else {
        loadMoreError.value = message;
      }
    } finally {
      _isRequestInFlight = false;
      if (!isClosed) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadMoreProducts() => fetchProducts(reset: false);

  Future<void> resetPagination() => fetchProducts(reset: true);
}
