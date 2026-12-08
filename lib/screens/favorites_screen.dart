import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import 'product_details_screen.dart';

/// Lists the favorite products. Swipe a row to remove it.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = ShopState.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('FAVORITES')),
      body: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          final favorites = shop.favorites;

          if (favorites.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message:
                  'Double-tap a piece on the home screen, or tap the heart, to save it here.',
              actionLabel: 'Browse jewelry',
              onAction: () => Navigator.pop(context),
            );
          }

          // Swipe left on any favorite row to remove it with an Undo option.
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final product = favorites[index];
              return Dismissible(
                key: ValueKey('favorite-${product.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppColors.babyPink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.delete_outline, color: AppColors.brown),
                ),
                onDismissed: (_) {
                  shop.toggleFavorite(product.id);
                  showMessage(
                    context,
                    '${product.name} removed from favorites',
                    actionLabel: 'Undo',
                    onAction: () => shop.toggleFavorite(product.id),
                  );
                },
                child: _FavoriteTile(product: product),
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(product: product),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ProductImage(product: product),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.goldDark,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Add to cart',
                icon: const Icon(Icons.add_shopping_cart_outlined),
                onPressed: () {
                  ShopState.instance.addToCart(product);
                  showMessage(context, '${product.name} added to cart');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
