import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/product_model.dart';
import 'package:mini_shop/data/providers/local_storage_provider.dart';
import 'package:mini_shop/modules/cart/controllers/cart_controller.dart';
import 'package:mini_shop/modules/cart/services/cart_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductModel _product({
  required int id,
  required double price,
  double discountPercentage = 0,
}) {
  return ProductModel(
    id: id,
    title: 'Product $id',
    description: 'Description',
    category: 'category',
    price: price,
    discountPercentage: discountPercentage,
    rating: 4.5,
    stock: 10,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageProvider storage;
  late CartController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    storage = await LocalStorageProvider().init();
    controller = CartController(CartStorageService(storage));
  });

  group('CartController totals', () {
    test('computes discounted line totals, subtotal, and quantity', () {
      final mouse = _product(id: 1, price: 200, discountPercentage: 10);
      final cable = _product(id: 2, price: 50);

      controller.addProduct(mouse, quantity: 2);
      controller.addProduct(cable);

      expect(controller.items, hasLength(2));
      expect(controller.items.first.discountedUnitPrice, 180);
      expect(controller.items.first.lineTotal, 360);
      expect(controller.items.last.discountedUnitPrice, 50);
      expect(controller.items.last.lineTotal, 50);
      expect(controller.totalQuantity, 3);
      expect(controller.subtotal, 410);
    });

    test('merges duplicate products and updates quantities correctly', () {
      final product = _product(id: 1, price: 100, discountPercentage: 25);

      controller.addProduct(product);
      controller.addProduct(product, quantity: 2);

      expect(controller.items, hasLength(1));
      expect(controller.quantityFor(1), 3);
      expect(controller.lineTotalFor(1), 225);

      controller.incrementQuantity(1);
      expect(controller.quantityFor(1), 4);
      expect(controller.subtotal, 300);

      controller.decrementQuantity(1);
      controller.decrementQuantity(1);
      controller.decrementQuantity(1);
      expect(controller.quantityFor(1), 1);
      expect(controller.totalQuantity, 1);
      expect(controller.subtotal, 75);

      controller.removeProduct(1);
      expect(controller.items, isEmpty);
      expect(controller.totalQuantity, 0);
      expect(controller.subtotal, 0);
    });

    test('persists cart changes and restores them from storage', () async {
      final product = _product(id: 5, price: 80, discountPercentage: 50);

      controller.addProduct(product, quantity: 2);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final restoredController = CartController(
        CartStorageService(storage),
      )..restoreCart();

      expect(restoredController.items, hasLength(1));
      expect(restoredController.items.single.productId, 5);
      expect(restoredController.quantityFor(5), 2);
      expect(restoredController.subtotal, 80);

      await restoredController.clear();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final afterClear = CartController(CartStorageService(storage))
        ..restoreCart();
      expect(afterClear.items, isEmpty);
      expect(afterClear.subtotal, 0);
    });
  });
}
