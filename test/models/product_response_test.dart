import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/product_category_model.dart';
import 'package:mini_shop/data/models/product_model.dart';
import 'package:mini_shop/data/models/product_response.dart';

void main() {
  group('ProductResponse.fromJson', () {
    test('parses products and pagination metadata', () {
      final response = ProductResponse.fromJson(<String, dynamic>{
        'products': [
          {
            'id': 1,
            'title': 'First',
            'price': 10,
            'stock': 5,
          },
          {
            'id': 2,
            'title': 'Second',
            'price': 20,
            'stock': 3,
          },
        ],
        'total': 100,
        'skip': 10,
        'limit': 10,
      });

      expect(response.products, hasLength(2));
      expect(response.products.first, isA<ProductModel>());
      expect(response.products.first.id, 1);
      expect(response.products.first.title, 'First');
      expect(response.products.last.id, 2);
      expect(response.total, 100);
      expect(response.skip, 10);
      expect(response.limit, 10);
    });

    test('ignores non-map product entries and defaults missing metadata', () {
      final response = ProductResponse.fromJson(<String, dynamic>{
        'products': [
          'invalid',
          123,
          null,
          {'id': 3, 'title': 'Valid'},
        ],
      });

      expect(response.products, hasLength(1));
      expect(response.products.single.id, 3);
      expect(response.products.single.title, 'Valid');
      expect(response.total, 0);
      expect(response.skip, 0);
      expect(response.limit, 0);
    });
  });

  group('ProductCategoryModel.fromJson', () {
    test('builds a display name from a string slug', () {
      final category = ProductCategoryModel.fromJson('home-decoration');

      expect(category.slug, 'home-decoration');
      expect(category.name, 'Home Decoration');
      expect(category.url, isNull);
    });

    test('parses a map payload and falls back when values are missing', () {
      final named = ProductCategoryModel.fromJson(<String, dynamic>{
        'slug': 'beauty',
        'name': 'Beauty',
        'url': 'https://dummyjson.com/products/category/beauty',
      });
      final slugOnly = ProductCategoryModel.fromJson(<String, dynamic>{
        'slug': 'mens_shoes',
        'name': '',
        'url': '  ',
      });

      expect(named.slug, 'beauty');
      expect(named.name, 'Beauty');
      expect(named.url, 'https://dummyjson.com/products/category/beauty');
      expect(slugOnly.slug, 'mens_shoes');
      expect(slugOnly.name, 'Mens Shoes');
      expect(slugOnly.url, isNull);
    });
  });
}
