import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import 'favorite_button.dart';
import 'product_image.dart';

/// Product tile used in the grid.
///
/// Gestures:
///  - tap: open details
///  - double tap: add / remove favorite
///  - long press: quick add to cart
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  void _handleDoubleTap(BuildContext context) {
    final added = ShopState.instance.toggleFavorite(product.id);
    showMessage(
      context,
      added
          ? '${product.name} added to favorites'
          : '${product.name} removed from favorites',
    );
  }

  void _handleLongPress(BuildContext context) {
    ShopState.instance.addToCart(product);
    showMessage(context, '${product.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    // Each grid cell is a white rounded card divided vertically into:
    // 1) Product photo area (Expanded) with a floating heart icon in the top-right.
    // 2) Product title and price below the photo.
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: InkWell(
        onTap: onTap,
        onDoubleTap: () => _handleDoubleTap(context),
        onLongPress: () => _handleLongPress(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top area: fills remaining vertical space with the product photo.
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Hero animation smoothly expands this photo into ProductDetailsScreen.
                  Hero(
                    tag: 'product-${product.id}',
                    child: ProductImage(product: product),
                  ),
                  // Floating circular favorite heart icon layered over the top-right corner.
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(productId: product.id, onCard: true),
                  ),
                ],
              ),
            ),
            // Bottom area: jewelry name and formatted price in TND.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPrice(product.price),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.goldDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
