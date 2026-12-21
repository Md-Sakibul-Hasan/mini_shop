import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/product_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('parses a complete product payload', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': 7,
        'title': 'Wireless Mouse',
        'description': 'A compact wireless mouse.',
        'category': 'computer-accessories',
        'price': 49.5,
        'discountPercentage': 10.2,
        'rating': 4.6,
        'stock': 12,
        'tags': ['mouse', 'wireless'],
        'brand': 'Acme',
        'sku': 'ACM-MOU-01',
        'weight': 3.5,
        'dimensions': {
          'width': 6.1,
          'height': 3.2,
          'depth': 10.4,
        },
        'warrantyInformation': '1 year warranty',
        'shippingInformation': 'Ships in 2 days',
        'availabilityStatus': 'In Stock',
        'reviews': [
          {
            'rating': 5,
            'comment': 'Great mouse',
            'date': '2026-01-01T10:00:00.000Z',
            'reviewerName': 'Jane Doe',
            'reviewerEmail': 'jane@example.com',
          },
        ],
        'returnPolicy': '30 days return',
        'minimumOrderQuantity': 1,
        'meta': {
          'createdAt': '2026-01-01T00:00:00.000Z',
          'updatedAt': '2026-02-01T00:00:00.000Z',
          'barcode': '1234567890',
          'qrCode': 'https://example.com/qr.png',
        },
        'thumbnail': 'https://example.com/thumb.jpg',
        'images': ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
      });

      expect(product.id, 7);
      expect(product.title, 'Wireless Mouse');
      expect(product.description, 'A compact wireless mouse.');
      expect(product.category, 'computer-accessories');
      expect(product.price, 49.5);
      expect(product.discountPercentage, 10.2);
      expect(product.rating, 4.6);
      expect(product.stock, 12);
      expect(product.tags, ['mouse', 'wireless']);
      expect(product.brand, 'Acme');
      expect(product.sku, 'ACM-MOU-01');
      expect(product.weight, 3.5);
      expect(product.dimensions.width, 6.1);
      expect(product.dimensions.height, 3.2);
      expect(product.dimensions.depth, 10.4);
      expect(product.warrantyInformation, '1 year warranty');
      expect(product.shippingInformation, 'Ships in 2 days');
      expect(product.availabilityStatus, 'In Stock');
      expect(product.reviews, hasLength(1));
      expect(product.reviews.first.rating, 5);
      expect(product.reviews.first.comment, 'Great mouse');
      expect(product.reviews.first.reviewerName, 'Jane Doe');
      expect(product.returnPolicy, '30 days return');
      expect(product.minimumOrderQuantity, 1);
      expect(product.meta.createdAt, '2026-01-01T00:00:00.000Z');
      expect(product.meta.barcode, '1234567890');
      expect(product.thumbnail, 'https://example.com/thumb.jpg');
      expect(product.images, [
        'https://example.com/1.jpg',
        'https://example.com/2.jpg',
      ]);
    });

    test('coerces string numbers and applies defaults for missing fields', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': '42',
        'title': 'Keyboard',
        'price': '99.99',
        'discountPercentage': '5',
        'rating': '4',
        'stock': '8.0',
        'brand': '   ',
        'tags': ['mechanical', null, 123],
      });

      expect(product.id, 42);
      expect(product.title, 'Keyboard');
      expect(product.price, 99.99);
      expect(product.discountPercentage, 5.0);
      expect(product.rating, 4.0);
      expect(product.stock, 8);
      expect(product.brand, isNull);
      expect(product.tags, ['mechanical', '123']);
      expect(product.description, '');
      expect(product.category, '');
      expect(product.dimensions.width, 0);
      expect(product.reviews, isEmpty);
      expect(product.images, isEmpty);
      expect(product.meta.createdAt, isNull);
    });

    test('handles invalid numeric values without throwing', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': 'not-a-number',
        'price': 'free',
        'discountPercentage': null,
        'rating': <String, dynamic>{},
        'stock': [],
      });

      expect(product.id, 0);
      expect(product.price, 0);
      expect(product.discountPercentage, 0);
      expect(product.rating, 0);
      expect(product.stock, 0);
    });
  });
}
