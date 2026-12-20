import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/hero_tags.dart';
import '../../../core/widgets/shimmer_box.dart';
import '../../../data/models/product_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/product_details_controller.dart';
import '../widgets/product_image_gallery.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: Obx(() {
        final product = controller.product.value;

        if (controller.isLoading.value && product == null) {
          return const _ProductDetailsLoading();
        }

        final error = controller.errorMessage.value;
        if (error != null && product == null) {
          return _ProductDetailsError(
            message: error,
            onRetry: controller.retry,
          );
        }

        if (product == null) {
          return _ProductDetailsError(
            message: 'Product not found.',
            onRetry: controller.retry,
          );
        }

        return _ProductDetailsContent(product: product);
      }),
      bottomNavigationBar: Obx(() {
        final product = controller.product.value;
        if (product == null) return const SizedBox.shrink();
        return _AddToCartBar(product: product);
      }),
    );
  }
}

class _ProductDetailsContent extends StatelessWidget {
  const _ProductDetailsContent({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final images = _galleryImages(product);
    final brand = product.brand?.trim();
    final displayBrand =
        brand == null || brand.isEmpty ? 'Unbranded' : brand;
    final hasDiscount = product.discountPercentage > 0;
    final discountedPrice =
        product.price * (1 - product.discountPercentage / 100);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 1,
                child: ProductImageGallery(
                  images: images,
                  heroTag: productImageHeroTag(product.id),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayBrand,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(product.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 18,
                          color: product.stock > 0
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          product.stock > 0
                              ? '${product.stock} in stock'
                              : 'Out of stock',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: product.stock > 0
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '\$${discountedPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hasDiscount)
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (hasDiscount)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.error,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '-${product.discountPercentage.toStringAsFixed(0)}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onError,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 32),
                Text('Description', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _galleryImages(ProductModel product) {
    final images = product.images
        .where((url) => url.trim().isNotEmpty)
        .toList(growable: false);
    final thumbnail = product.thumbnail?.trim();

    if (thumbnail != null && thumbnail.isNotEmpty) {
      return [
        thumbnail,
        ...images.where((url) => url != thumbnail),
      ];
    }
    return images;
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final outOfStock = product.stock <= 0;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: outOfStock
                ? null
                : () {
                    Get.find<CartController>().addProduct(product);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Added to cart.'),
                        ),
                      );
                  },
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: Text(outOfStock ? 'Out of Stock' : 'Add to Cart'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductDetailsLoading extends StatelessWidget {
  const _ProductDetailsLoading();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          AspectRatio(
            aspectRatio: 1,
            child: ShimmerBox(borderRadius: 0),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 90, height: 14, borderRadius: 6),
                SizedBox(height: 12),
                ShimmerBox(height: 24, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 200, height: 24, borderRadius: 6),
                SizedBox(height: 16),
                ShimmerBox(width: 140, height: 20, borderRadius: 6),
                SizedBox(height: 24),
                ShimmerBox(height: 16, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBox(height: 16, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 220, height: 16, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductDetailsError extends StatelessWidget {
  const _ProductDetailsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Could not load product',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
