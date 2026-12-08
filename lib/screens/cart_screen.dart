import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_selector.dart';
import 'checkout_screen.dart';

/// Shopping cart. Swipe an item to remove it, or use the quantity buttons.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = ShopState.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('YOUR CART')),
      body: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          if (shop.isCartEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add a piece you love and it will wait for you here.',
              actionLabel: 'Browse jewelry',
              onAction: () => Navigator.pop(context),
            );
          }

          final items = shop.cartItems;

          return Column(
            children: [
              // Scrollable list of cart items supporting swipe-to-remove.
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: ValueKey('cart-${item.product.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: AppColors.babyPink,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: AppColors.brown,
                        ),
                      ),
                      onDismissed: (_) {
                        shop.removeFromCart(item.product.id);
                        showMessage(
                          context,
                          '${item.product.name} removed from cart',
                          actionLabel: 'Undo',
                          onAction: () => shop.restoreItem(item),
                        );
                      },
                      child: _CartTile(item: item),
                    );
                  },
                ),
              ),
              // Sticky bottom subtotal and Checkout / Clear actions.
              _CartSummary(
                total: shop.cartTotal,
                onCheckout: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckoutScreen(
                        items: List<CartItem>.of(shop.cartItems),
                        subtotal: shop.cartTotal,
                      ),
                    ),
                  );
                },
                onClear: shop.clearCart,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final shop = ShopState.instance;
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.beige),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ProductImage(product: product),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(fontSize: 12, color: AppColors.mutedBrown),
                ),
                const SizedBox(height: 6),
                QuantitySelector(
                  quantity: item.quantity,
                  onIncrement: () => shop.changeQuantity(product.id, 1),
                  onDecrement: () => shop.changeQuantity(product.id, -1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatPrice(item.subtotal),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.goldDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.total,
    required this.onCheckout,
    required this.onClear,
  });

  final double total;
  final VoidCallback onCheckout;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.beige)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: TextStyle(fontSize: 16)),
                  Text(
                    formatPrice(total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Delivery is chosen at checkout.',
                  style: TextStyle(fontSize: 12, color: AppColors.mutedBrown),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onCheckout,
                  child: const Text('Checkout'),
                ),
              ),
              TextButton(onPressed: onClear, child: const Text('Clear cart')),
            ],
          ),
        ),
      ),
    );
  }
}
