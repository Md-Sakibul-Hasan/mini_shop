import 'package:get/get.dart';

import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_item_model.dart';

class CheckoutController extends GetxController {
  CheckoutController(this._cart);

  static const double deliveryCharge = 5.00;

  final CartController _cart;

  RxList<CartItemModel> get items => _cart.items;

  double get subtotal => _cart.subtotal;

  int get totalQuantity => _cart.totalQuantity;

  double get grandTotal => subtotal + deliveryCharge;

  bool get canCheckout => items.isNotEmpty;

  bool placeOrder() {
    if (!canCheckout) return false;

    _cart.clear();
    return true;
  }
}
