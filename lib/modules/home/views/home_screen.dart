import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_state_view.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_section.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_search_field.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_grid_placeholder.dart';
import '../widgets/section_header.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(
        onCartTap: () => Get.toNamed<void>(AppRoutes.cart),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: controller.refreshProducts,
            child: CustomScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeSearchField(
                          controller: controller.searchController,
                          onChanged: controller.onSearchChanged,
                          onClear: controller.clearSearch,
                        ),
                        Obx(() {
                          if (controller.isConnected.value) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: OfflineBanner(
                              onRetry: controller.refreshProducts,
                            ),
                          );
                        }),
                        const SizedBox(height: 20),
                        Obx(
                          () => CategorySection(
                            categories: controller.categories
                                .toList(growable: false),
                            selectedSlug: controller.selectedCategory.value,
                            isLoading: controller.isLoadingCategories.value,
                            errorMessage: controller.categoriesError.value,
                            onRetry: controller.fetchCategories,
                            onSelected: controller.onCategorySelected,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const SectionHeader(title: 'Popular Products'),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  sliver: Obx(() {
                    if (controller.isLoading.value) {
                      return const ProductGridPlaceholder();
                    }

                    final error = controller.errorMessage.value;
                    if (error != null) {
                      return SliverToBoxAdapter(
                        child: AppErrorView(
                          title: 'Could not load products',
                          message: error,
                          isOffline: controller.offlineError.value,
                          onRetry: () => controller.refreshProducts(),
                        ),
                      );
                    }

                    if (controller.products.isEmpty) {
                      final query = controller.activeQuery.value.trim();
                      final category = controller.selectedCategory.value;
                      final hasQuery = query.isNotEmpty;
                      final hasCategory =
                          category != null && category.isNotEmpty;

                      return SliverToBoxAdapter(
                        child: AppEmptyView(
                          icon: hasQuery
                              ? Icons.search_off_rounded
                              : Icons.inventory_2_outlined,
                          title: hasQuery
                              ? 'No products found for "$query"'
                              : 'No products found',
                          message: hasQuery
                              ? 'Try a different search term or browse all categories.'
                              : hasCategory
                                  ? 'No products are available in this category.'
                                  : 'There are no products to show right now.',
                          actionLabel: hasQuery
                              ? 'Clear search'
                              : hasCategory
                                  ? 'Show all'
                                  : null,
                          onAction: hasQuery
                              ? controller.clearSearch
                              : hasCategory
                                  ? controller.selectAllCategories
                                  : null,
                        ),
                      );
                    }

                    return SliverMainAxisGroup(
                      slivers: [
                        ProductGrid(
                          products:
                              controller.products.toList(growable: false),
                          onProductTap: (product) => Get.toNamed(
                            AppRoutes.productDetails,
                            arguments: product,
                            parameters: {'id': '${product.id}'},
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _PaginationFooter(
                            isLoadingMore: controller.isLoadingMore.value,
                            errorMessage: controller.loadMoreError.value,
                            hasMore: controller.hasMore,
                            onRetry: () => controller.loadMoreProducts(),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoadingMore,
    required this.errorMessage,
    required this.hasMore,
    required this.onRetry,
  });

  final bool isLoadingMore;
  final String? errorMessage;
  final bool hasMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: AppInlineError(
          message: errorMessage!,
          onRetry: onRetry,
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Center(
          child: Text(
            "You've reached the end",
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
