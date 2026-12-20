import 'package:flutter/material.dart';

class CartIconButton extends StatelessWidget {
  const CartIconButton({
    super.key,
    this.count = 0,
    this.onTap,
  });

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Cart',
      icon: Badge.count(
        count: count,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
