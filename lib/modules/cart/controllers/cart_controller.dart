import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../models/cart_item_model.dart';

class CartController extends GetxController {
  final RxList<CartItemModel> items = <CartItemModel>[].obs;

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.lineTotal);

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
      return;
    }

    items.add(CartItemModel.fromProduct(product, quantity: quantity));
  }

  void incrementQuantity(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return;

    final existing = items[index];
    items[index] = existing.copyWith(quantity: existing.quantity + 1);
  }

  void decrementQuantity(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return;

    final existing = items[index];
    if (existing.quantity <= 1) return;

    items[index] = existing.copyWith(quantity: existing.quantity - 1);
  }

  void removeProduct(int productId) {
    items.removeWhere((item) => item.productId == productId);
  }

  void clear() {
    items.clear();
  }

  int _indexOf(int productId) {
    return items.indexWhere((item) => item.productId == productId);
  }
}
