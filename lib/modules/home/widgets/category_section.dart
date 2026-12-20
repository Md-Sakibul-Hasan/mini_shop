import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_box.dart';
import '../../../data/models/product_category_model.dart';
import 'section_header.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.categories,
    this.selectedSlug,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onSelected,
  });

  final List<ProductCategoryModel> categories;
  final String? selectedSlug;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final ValueChanged<String?>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Categories'),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: _buildContent(context),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading && categories.isEmpty) {
      return _shimmerRow();
    }

    if (errorMessage != null && categories.isEmpty) {
      return _CategoryError(message: errorMessage!, onRetry: onRetry);
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: categories.length + 1,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _CategoryChip(
            label: 'All',
            selected: selectedSlug == null,
            onTap: onSelected == null ? null : () => onSelected!(null),
          );
        }

        final category = categories[index - 1];
        final label = category.name.isNotEmpty ? category.name : category.slug;

        return _CategoryChip(
          label: label,
          selected: selectedSlug == category.slug,
          onTap: onSelected == null
              ? null
              : () => onSelected!(category.slug),
        );
      },
    );
  }

  Widget _shimmerRow() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) => const ShimmerBox(
        width: 92,
        height: 44,
        borderRadius: 999,
      ),
    );
  }
}

class _CategoryError extends StatelessWidget {
  const _CategoryError({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 18,
          color: colorScheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.error,
            ),
          ),
        ),
        if (onRetry != null)
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: selected
          ? colorScheme.primary
          : colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
