import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/product_response.dart';
import '../../../data/repositories/product_repository.dart';

class HomeController extends GetxController {
  HomeController(this._repository);

  static const int pageSize = 10;
  static const Duration searchDebounceDuration = Duration(milliseconds: 400);
  static const double _loadMoreThreshold = 300;

  final ProductRepository _repository;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString loadMoreError = RxnString();
  final RxInt total = 0.obs;
  final RxInt skip = 0.obs;
  final RxInt limit = pageSize.obs;
  final RxString searchQuery = ''.obs;
  final RxString activeQuery = ''.obs;
  final RxnString selectedCategory = RxnString();

  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  Timer? _searchDebounceTimer;
  int _generation = 0;

  bool get hasMore => products.length < total.value;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_handleScroll);
    _loadFirstPage(query: '');
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    scrollController.removeListener(_handleScroll);
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _handleScroll() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      loadMoreProducts();
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(searchDebounceDuration, () {
      _applySearch(value);
    });
  }

  void clearSearch() {
    _searchDebounceTimer?.cancel();
    searchController.clear();
    searchQuery.value = '';

    if (activeQuery.value.isEmpty) return;

    activeQuery.value = '';
    _loadFirstPage(query: '');
  }

  void _applySearch(String value) {
    if (isClosed) return;

    final query = value.trim();
    if (query == activeQuery.value) return;

    activeQuery.value = query;
    if (query.isNotEmpty) {
      selectedCategory.value = null;
    }
    _loadFirstPage(query: query);
  }

  Future<ProductResponse> _fetchPage({
    required int skip,
    required int limit,
    required String query,
  }) {
    if (query.isEmpty) {
      return _repository.getProducts(limit: limit, skip: skip);
    }
    return _repository.searchProducts(query, limit: limit, skip: skip);
  }

  Future<void> _loadFirstPage({required String query}) async {
    if (isClosed) return;
    _searchDebounceTimer?.cancel();

    final generation = ++_generation;
    final trimmedQuery = query.trim();

    isLoading.value = true;
    isLoadingMore.value = false;
    errorMessage.value = null;
    loadMoreError.value = null;
    skip.value = 0;
    total.value = 0;

    try {
      final response = await _fetchPage(
        skip: 0,
        limit: pageSize,
        query: trimmedQuery,
      );

      if (isClosed || generation != _generation) return;

      limit.value = response.limit;
      total.value = response.total;
      products.assignAll(response.products);
      skip.value = response.skip + response.products.length;
    } on ApiException catch (exception) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = exception.message;
    } catch (_) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      if (!isClosed && generation == _generation) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreProducts() async {
    if (isClosed) return;
    if (isLoading.value || isLoadingMore.value) return;
    if (!hasMore) return;

    final generation = _generation;
    final query = activeQuery.value;

    isLoadingMore.value = true;
    loadMoreError.value = null;

    try {
      final response = await _fetchPage(
        skip: skip.value,
        limit: pageSize,
        query: query,
      );

      if (isClosed || generation != _generation) return;

      limit.value = response.limit;
      total.value = response.total;

      if (response.products.isEmpty) {
        total.value = products.length;
      } else {
        products.addAll(response.products);
      }

      skip.value = response.skip + response.products.length;
    } on ApiException catch (exception) {
      if (isClosed || generation != _generation) return;
      loadMoreError.value = exception.message;
    } catch (_) {
      if (isClosed || generation != _generation) return;
      loadMoreError.value = 'Something went wrong. Please try again.';
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> refreshProducts() => _loadFirstPage(query: activeQuery.value);

  Future<void> resetPagination() => _loadFirstPage(query: activeQuery.value);
}
