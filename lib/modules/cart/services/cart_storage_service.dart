import 'dart:async';
import 'dart:convert';

import '../../../data/models/product_model.dart';
import '../../../data/providers/local_storage_provider.dart';
import '../models/cart_item_model.dart';

class CartStorageService {
  CartStorageService(this._storage);

  static const String _cartKey = 'cart_items';

  final LocalStorageProvider _storage;

  String? _lastSerialized;
  Future<void> _writeQueue = Future<void>.value();

  List<CartItemModel> restoreCart() {
    final raw = _storage.getString(_cartKey);
    if (raw == null || raw.trim().isEmpty) {
      _lastSerialized = null;
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        unawaited(clearCart());
        return const [];
      }

      final items = <CartItemModel>[];
      for (final entry in decoded) {
        final item = _decodeItem(entry);
        if (item == null) continue;

        final index = items.indexWhere(
          (existing) => existing.productId == item.productId,
        );
        if (index == -1) {
          items.add(item);
        } else {
          final existing = items[index];
          items[index] = existing.copyWith(
            quantity: existing.quantity + item.quantity,
          );
        }
      }

      _lastSerialized = raw;
      return items;
    } catch (_) {
      _lastSerialized = null;
      unawaited(clearCart());
      return const [];
    }
  }

  Future<void> saveCart(List<CartItemModel> items) {
    if (items.isEmpty) {
      return clearCart();
    }

    final encoded = jsonEncode(
      items.map(_encodeItem).toList(growable: false),
    );
    if (encoded == _lastSerialized) {
      return _writeQueue;
    }

    _lastSerialized = encoded;
    _writeQueue = _writeQueue.then((_) async {
      try {
        await _storage.setString(_cartKey, encoded);
      } catch (_) {
        if (_lastSerialized == encoded) {
          _lastSerialized = null;
        }
      }
    });
    return _writeQueue;
  }

  Future<void> clearCart() {
    if (_lastSerialized == null && !_storage.containsKey(_cartKey)) {
      return _writeQueue;
    }

    _lastSerialized = null;
    _writeQueue = _writeQueue.then((_) async {
      try {
        await _storage.remove(_cartKey);
      } catch (_) {
        // Ignore storage failures to keep the cart usable.
      }
    });
    return _writeQueue;
  }

  Map<String, dynamic> _encodeItem(CartItemModel item) {
    return {
      'productId': item.productId,
      'quantity': item.quantity,
      'discountedUnitPrice': item.discountedUnitPrice,
      'product': item.product.toJson(),
    };
  }

  CartItemModel? _decodeItem(dynamic entry) {
    if (entry is! Map) return null;

    final productData = entry['product'];
    if (productData is! Map) return null;

    final product = ProductModel.fromJson(
      Map<String, dynamic>.from(productData),
    );
    final productId = _asInt(entry['productId']);
    final quantity = _asInt(entry['quantity']);
    final discountedUnitPrice = _asDouble(entry['discountedUnitPrice']);

    if (productId == null || productId <= 0) return null;
    if (quantity == null || quantity < 1) return null;
    if (discountedUnitPrice == null || discountedUnitPrice < 0) return null;

    return CartItemModel(
      product: product,
      productId: productId,
      quantity: quantity,
      discountedUnitPrice: discountedUnitPrice,
    );
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
