import 'package:flutter/material.dart';

import '../data/mock_products.dart';
import '../widgets/category_section.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_search_field.dart';
import '../widgets/product_grid.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HomeAppBar(cartItemCount: 3),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeSearchField(),
                      const SizedBox(height: 20),
                      const CategorySection(categories: mockCategories),
                      const SizedBox(height: 20),
                      const SectionHeader(title: 'Popular Products'),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: ProductGrid(products: mockProducts),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
