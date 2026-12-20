import 'package:flutter/material.dart';

import '../../../core/widgets/product_card.dart';
import '../../../data/models/product_model.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    this.onProductTap,
    this.spacing = 16,
  });

  final List<ProductModel> products;
  final ValueChanged<ProductModel>? onProductTap;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final itemWidth = (width - spacing) / 2;
        final itemHeight = itemWidth * 1.5;

        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: itemWidth / itemHeight,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: onProductTap == null
                    ? null
                    : () => onProductTap!(product),
              );
            },
            childCount: products.length,
          ),
        );
      },
    );
  }
}
