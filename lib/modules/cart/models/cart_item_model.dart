import '../../../data/models/product_model.dart';

class CartItemModel {
  const CartItemModel({
    required this.product,
    required this.productId,
    required this.quantity,
    required this.discountedUnitPrice,
  });

  factory CartItemModel.fromProduct(
    ProductModel product, {
    int quantity = 1,
  }) {
    final safeQuantity = quantity < 1 ? 1 : quantity;
    final discountedUnitPrice =
        product.price * (1 - product.discountPercentage / 100);

    return CartItemModel(
      product: product,
      productId: product.id,
      quantity: safeQuantity,
      discountedUnitPrice: discountedUnitPrice,
    );
  }

  final ProductModel product;
  final int productId;
  final int quantity;
  final double discountedUnitPrice;

  double get lineTotal => discountedUnitPrice * quantity;

  CartItemModel copyWith({
    ProductModel? product,
    int? productId,
    int? quantity,
    double? discountedUnitPrice,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      discountedUnitPrice: discountedUnitPrice ?? this.discountedUnitPrice,
    );
  }
}
