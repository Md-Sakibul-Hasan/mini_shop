import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/product_category_model.dart';
import '../models/product_model.dart';
import '../models/product_response.dart';

class ProductApiProvider {
  ProductApiProvider(this._client);

  final DioClient _client;

  Future<ProductResponse> getProducts({int limit = 10, int skip = 0}) async {
    final response = await _client.get(
      '/products',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return ProductResponse.fromJson(_asJsonMap(response.data));
  }

  Future<ProductResponse> searchProducts(
    String query, {
    int limit = 10,
    int skip = 0,
  }) async {
    final response = await _client.get(
      '/products/search',
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
    );
    return ProductResponse.fromJson(_asJsonMap(response.data));
  }

  Future<List<ProductCategoryModel>> getCategories() async {
    final response = await _client.get('/products/categories');
    final data = response.data;
    if (data is List) {
      return data
          .map((item) => ProductCategoryModel.fromJson(item))
          .toList(growable: false);
    }
    return const [];
  }

  Future<ProductResponse> getProductsByCategory(
    String slug, {
    int limit = 10,
    int skip = 0,
  }) async {
    final response = await _client.get(
      '/products/category/${Uri.encodeComponent(slug)}',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return ProductResponse.fromJson(_asJsonMap(response.data));
  }

  Future<ProductModel> getProductById(int id) async {
    final response = await _client.get('/products/$id');
    return ProductModel.fromJson(_asJsonMap(response.data));
  }
}

Map<String, dynamic> _asJsonMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const ApiException('Unexpected response format.');
}
