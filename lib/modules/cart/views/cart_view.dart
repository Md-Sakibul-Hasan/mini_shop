import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_state_view.dart';
import '../controllers/cart_controller.dart';
import '../widgets/cart_item_card.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: Obx(() {
        final items = controller.items.toList(growable: false);

        if (items.isEmpty) {
          return AppEmptyView(
            icon: Icons.remove_shopping_cart_outlined,
            title: 'Your cart is empty',
            message: 'Browse products and add something you like.',
            actionLabel: 'Start Shopping',
            actionIcon: Icons.storefront_outlined,
            onAction: () {
              if (Navigator.of(context).canPop()) {
                Get.back<void>();
              } else {
                Get.offNamed<void>(AppRoutes.home);
              }
            },
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return CartItemCard(
                    item: item,
                    onIncrement: () =>
                        controller.incrementQuantity(item.productId),
                    onDecrement: () =>
                        controller.decrementQuantity(item.productId),
                    onRemove: () =>
                        controller.removeProduct(item.productId),
                  );
                },
              ),
            ),
            _CartSummaryBar(
              subtotal: controller.subtotal,
              totalQuantity: controller.totalQuantity,
            ),
          ],
        );
      }),
    );
  }
}

class _CartSummaryBar extends StatelessWidget {
  const _CartSummaryBar({
    required this.subtotal,
    required this.totalQuantity,
  });

  final double subtotal;
  final int totalQuantity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final itemLabel = totalQuantity == 1 ? 'item' : 'items';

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Subtotal ($totalQuantity $itemLabel)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatUsd(subtotal),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Get.toNamed<void>(AppRoutes.checkout),
                child: const Text('Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
