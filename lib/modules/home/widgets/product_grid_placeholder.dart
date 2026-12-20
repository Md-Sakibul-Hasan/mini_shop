import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_box.dart';

class ProductGridPlaceholder extends StatelessWidget {
  const ProductGridPlaceholder({
    super.key,
    this.itemCount = 6,
    this.spacing = 16,
  });

  final int itemCount;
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
            (context, index) => const _PlaceholderCard(),
            childCount: itemCount,
          ),
        );
      },
    );
  }
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ShimmerBox(borderRadius: 0)),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 14, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 90, height: 14, borderRadius: 6),
                SizedBox(height: 10),
                ShimmerBox(width: 60, height: 18, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
