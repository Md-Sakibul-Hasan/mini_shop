import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/utils/error_helpers.dart';
import '../../../data/models/product_category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/product_response.dart';
import '../../../data/repositories/product_repository.dart';

class HomeController extends GetxController {
  HomeController(this._repository, this._connectivity);

  static const int pageSize = 10;
  static const Duration searchDebounceDuration = Duration(milliseconds: 400);
  static const double _loadMoreThreshold = 300;

  final ProductRepository _repository;
  final ConnectivityService _connectivity;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<ProductCategoryModel> categories = <ProductCategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isLoadingCategories = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString loadMoreError = RxnString();
  final RxnString categoriesError = RxnString();
  final RxBool offlineError = false.obs;
  final RxInt total = 0.obs;
  final RxInt skip = 0.obs;
  final RxInt limit = pageSize.obs;
  final RxString searchQuery = ''.obs;
  final RxString activeQuery = ''.obs;
  final RxnString selectedCategory = RxnString();

  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  Timer? _searchDebounceTimer;
  StreamSubscription<bool>? _connectivitySubscription;
  int _generation = 0;

  bool get hasMore => products.length < total.value;

  RxBool get isConnected => _connectivity.isConnected;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_handleScroll);
    _connectivitySubscription = _connectivity.isConnected.listen((connected) {
      if (isClosed || !connected) return;

      if (errorMessage.value != null && products.isEmpty && !isLoading.value) {
        _loadFirstPage();
      }
      if (categoriesError.value != null && !isLoadingCategories.value) {
        fetchCategories();
      }
    });
    _loadFirstPage();
    fetchCategories();
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    _connectivitySubscription?.cancel();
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
    _loadFirstPage();
  }

  void _applySearch(String value) {
    if (isClosed) return;

    final query = value.trim();
    if (query == activeQuery.value) return;

    activeQuery.value = query;
    if (query.isNotEmpty) {
      selectedCategory.value = null;
    }
    _loadFirstPage();
  }

  Future<void> fetchCategories() async {
    if (isClosed || isLoadingCategories.value) return;

    isLoadingCategories.value = true;
    categoriesError.value = null;

    try {
      final result = await _repository.getCategories();
      if (isClosed) return;
      categories.assignAll(result);
    } on ApiException catch (exception) {
      if (isClosed) return;
      categoriesError.value = userFriendlyErrorMessage(exception);
    } catch (error) {
      if (isClosed) return;
      categoriesError.value = userFriendlyErrorMessage(error);
    } finally {
      if (!isClosed) {
        isLoadingCategories.value = false;
      }
    }
  }

  void onCategorySelected(String? slug) {
    if (slug == null) {
      selectAllCategories();
    } else {
      selectCategory(slug);
    }
  }

  void selectAllCategories() {
    final hadFilter = activeQuery.value.isNotEmpty ||
        searchQuery.value.isNotEmpty ||
        selectedCategory.value != null;

    _searchDebounceTimer?.cancel();
    searchController.clear();
    searchQuery.value = '';
    activeQuery.value = '';
    selectedCategory.value = null;

    if (hadFilter) {
      _loadFirstPage();
    }
  }

  void selectCategory(String slug) {
    if (slug.isEmpty) return;

    final hadSearch = activeQuery.value.isNotEmpty ||
        searchQuery.value.isNotEmpty ||
        searchController.text.isNotEmpty;
    final sameCategory = selectedCategory.value == slug;

    _searchDebounceTimer?.cancel();
    searchController.clear();
    searchQuery.value = '';
    activeQuery.value = '';

    if (sameCategory && !hadSearch) return;

    selectedCategory.value = slug;
    _loadFirstPage();
  }

  Future<ProductResponse> _fetchPage({
    required int skip,
    required int limit,
    required String query,
    required String? category,
  }) {
    if (query.isNotEmpty) {
      return _repository.searchProducts(query, limit: limit, skip: skip);
    }
    if (category != null && category.isNotEmpty) {
      return _repository.getProductsByCategory(
        category,
        limit: limit,
        skip: skip,
      );
    }
    return _repository.getProducts(limit: limit, skip: skip);
  }

  Future<void> _loadFirstPage() async {
    if (isClosed) return;
    _searchDebounceTimer?.cancel();

    final generation = ++_generation;
    final query = activeQuery.value.trim();
    final category = selectedCategory.value;

    isLoading.value = true;
    isLoadingMore.value = false;
    errorMessage.value = null;
    offlineError.value = false;
    loadMoreError.value = null;
    skip.value = 0;
    total.value = 0;

    try {
      final response = await _fetchPage(
        skip: 0,
        limit: pageSize,
        query: query,
        category: category,
      );

      if (isClosed || generation != _generation) return;

      limit.value = response.limit;
      total.value = response.total;
      products.assignAll(response.products);
      skip.value = response.skip + response.products.length;
    } on ApiException catch (exception) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = userFriendlyErrorMessage(exception);
      offlineError.value = isOfflineError(exception);
    } catch (error) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = userFriendlyErrorMessage(error);
      offlineError.value = false;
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
    final category = selectedCategory.value;

    isLoadingMore.value = true;
    loadMoreError.value = null;

    try {
      final response = await _fetchPage(
        skip: skip.value,
        limit: pageSize,
        query: query,
        category: category,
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
      loadMoreError.value = userFriendlyErrorMessage(exception);
    } catch (error) {
      if (isClosed || generation != _generation) return;
      loadMoreError.value = userFriendlyErrorMessage(error);
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> refreshProducts() async {
    await Future.wait([
      _loadFirstPage(),
      fetchCategories(),
    ]);
  }

  Future<void> resetPagination() => _loadFirstPage();
}
