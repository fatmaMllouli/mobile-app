import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_image.dart';
import 'admin_product_form_screen.dart';

/// Admin panel for adding new products with Camera/Gallery photos and managing
/// custom boutique items.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  /// Opens the product form either to create a new piece or edit [product].
  Future<void> _openForm(BuildContext context, {Product? product}) async {
    final saved = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (context) => AdminProductFormScreen(product: product),
      ),
    );
    if (saved == null || !context.mounted) return;
    showMessage(
      context,
      product == null
          ? '${saved.name} added to the boutique'
          : '${saved.name} updated',
    );
  }

  /// Prompts for confirmation before removing a custom product from the store.
  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('Delete product?'),
        content: Text('Remove "${product.name}" from the boutique catalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ShopState.instance.removeProduct(product.id);
    if (!context.mounted) return;
    showMessage(context, '${product.name} removed');
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopState.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BOUTIQUE ADMIN'),
        actions: [
          IconButton(
            tooltip: 'Add product',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _openForm(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          final custom = shop.customProducts;
          final all = shop.allProducts;
          final defaults = all.where((p) => !p.isCustom).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _AdminHeroCard(
                totalCount: all.length,
                customCount: custom.length,
                onAdd: () => _openForm(context),
              ),
              const SizedBox(height: 22),
              _SectionHeader(
                title: 'Added Products',
                count: custom.length,
              ),
              const SizedBox(height: 10),
              if (custom.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.beige),
                  ),
                  child: const Text(
                    'No custom products yet. Tap "Add new product" above to '
                    'take a photo or choose one from your gallery.',
                    style: TextStyle(color: AppColors.mutedBrown, height: 1.4),
                  ),
                )
              else
                for (final product in custom) ...[
                  _AdminProductTile(
                    product: product,
                    onEdit: () => _openForm(context, product: product),
                    onDelete: () => _confirmDelete(context, product),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 18),
              _SectionHeader(
                title: 'Boutique Collection',
                count: defaults.length,
              ),
              const SizedBox(height: 10),
              for (final product in defaults) ...[
                _AdminProductTile(product: product),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AdminHeroCard extends StatelessWidget {
  const _AdminHeroCard({
    required this.totalCount,
    required this.customCount,
    required this.onAdd,
  });

  final int totalCount;
  final int customCount;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.babyPink, AppColors.beige],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manage catalog',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$totalCount pieces in store · $customCount added by admin',
            style: const TextStyle(fontSize: 13, color: AppColors.mutedBrown),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_a_photo_outlined, size: 20),
              label: const Text('Add new product'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.beige,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminProductTile extends StatelessWidget {
  const _AdminProductTile({
    required this.product,
    this.onEdit,
    this.onDelete,
  });

  final Product product;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.beige),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 68,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (product.isCustom) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.blush,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Added',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.goldDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${product.category} · ${product.karat}k'
                  '${product.weightGrams > 0 ? ' · ${product.weightGrams.toStringAsFixed(1)}g' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedBrown,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldDark,
                  ),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit product',
              icon: const Icon(Icons.edit_outlined, color: AppColors.brown),
              onPressed: onEdit,
            ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete product',
              icon: const Icon(Icons.delete_outline, color: AppColors.heart),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
