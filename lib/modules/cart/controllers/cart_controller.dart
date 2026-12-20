import 'dart:async';

import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../models/cart_item_model.dart';
import '../services/cart_storage_service.dart';

class CartController extends GetxController {
  CartController(this._storage);

  final CartStorageService _storage;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.lineTotal);

  void restoreCart() {
    items.assignAll(_storage.restoreCart());
  }

  bool contains(int productId) => _indexOf(productId) != -1;

  int quantityFor(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return 0;
    return items[index].quantity;
  }

  double lineTotalFor(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return 0;
    return items[index].lineTotal;
  }

  void addProduct(ProductModel product, {int quantity = 1}) {
    if (quantity < 1) return;

    final index = _indexOf(product.id);
    if (index != -1) {
      final existing = items[index];
      items[index] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
      unawaited(_persist());
      return;
    }

    items.add(CartItemModel.fromProduct(product, quantity: quantity));
    unawaited(_persist());
  }

  void incrementQuantity(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return;

    final existing = items[index];
    items[index] = existing.copyWith(quantity: existing.quantity + 1);
    unawaited(_persist());
  }

  void decrementQuantity(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return;

    final existing = items[index];
    if (existing.quantity <= 1) return;

    items[index] = existing.copyWith(quantity: existing.quantity - 1);
    unawaited(_persist());
  }

  void removeProduct(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return;

    items.removeAt(index);
    unawaited(_persist());
  }

  Future<void> clear() async {
    if (items.isEmpty) {
      await _storage.clearCart();
      return;
    }

    items.clear();
    await _persist();
  }

  Future<void> _persist() {
    return _storage.saveCart(items.toList(growable: false));
  }

  int _indexOf(int productId) {
    return items.indexWhere((item) => item.productId == productId);
  }
}
