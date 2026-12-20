import '../../core/network/api_exception.dart';
import '../models/product_category_model.dart';
import '../models/product_model.dart';
import '../models/product_response.dart';
import '../providers/product_api_provider.dart';

class ProductRepository {
  ProductRepository(this._apiProvider);

  final ProductApiProvider _apiProvider;

  Future<ProductResponse> getProducts({int limit = 10, int skip = 0}) {
    return _run(() => _apiProvider.getProducts(limit: limit, skip: skip));
  }

  Future<ProductResponse> searchProducts(
    String query, {
    int limit = 10,
    int skip = 0,
  }) {
    return _run(
      () => _apiProvider.searchProducts(query, limit: limit, skip: skip),
    );
  }

  Future<List<ProductCategoryModel>> getCategories() {
    return _run(_apiProvider.getCategories);
  }

  Future<ProductResponse> getProductsByCategory(
    String slug, {
    int limit = 10,
    int skip = 0,
  }) {
    return _run(
      () => _apiProvider.getProductsByCategory(
        slug,
        limit: limit,
        skip: skip,
      ),
    );
  }

  Future<ProductModel> getProductDetails(int id) {
    return _run(() => _apiProvider.getProductById(id));
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }
}
