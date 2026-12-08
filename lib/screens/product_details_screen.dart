import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/launcher_service.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import '../widgets/badge_icon_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/info_pill.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_selector.dart';
import 'cart_screen.dart';

/// Details of one product. The [Product] is received through the constructor.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  Product get _product => widget.product;

  /// Finds other pieces in the same category for the "You may also like" carousel.
  List<Product> get _related => ShopState.instance.allProducts
      .where((p) => p.category == _product.category && p.id != _product.id)
      .toList();

  void _increment() {
    if (_quantity < ShopState.maxQuantity) {
      setState(() => _quantity++);
    }
  }

  void _decrement() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  void _openCart() {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
  }

  void _openRelated(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  /// Adds the selected quantity of this piece to the shared cart state.
  void _addToCart() {
    ShopState.instance.addToCart(_product, quantity: _quantity);
    showMessage(
      context,
      '${_product.name} x$_quantity added to cart',
      actionLabel: 'View cart',
      onAction: _openCart,
    );
  }

  /// Launches WhatsApp with a pre-filled single-product order message.
  Future<void> _orderOnWhatsApp() async {
    final total = _product.price * _quantity;
    final message = 'Hello Orelle Bijoux! I would like to order:\n'
        '- ${_product.name} x$_quantity\n'
        'Total: ${formatPrice(total)}';
    final opened = await LauncherService.openWhatsApp(message);
    if (!mounted) return;
    if (!opened) {
      showMessage(context, 'Could not open WhatsApp on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final related = _related;

    return Scaffold(
      appBar: AppBar(
        title: Text(_product.name),
        actions: [
          FavoriteButton(productId: _product.id),
          ListenableBuilder(
            listenable: ShopState.instance,
            builder: (context, _) => BadgeIconButton(
              icon: Icons.shopping_bag_outlined,
              count: ShopState.instance.cartCount,
              tooltip: 'Cart',
              onPressed: _openCart,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Hero(
              tag: 'product-${_product.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: ProductImage(product: _product),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _product.name,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatPrice(_product.price),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(
                icon: Icons.workspace_premium_outlined,
                label: '${_product.karat}k gold',
              ),
              InfoPill(
                icon: Icons.scale_outlined,
                label: '${_product.weightGrams.toStringAsFixed(1)} g',
              ),
              InfoPill(
                icon: Icons.category_outlined,
                label: _product.category,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _product.description,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.beige),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Quantity', style: TextStyle(fontSize: 15)),
                    QuantitySelector(
                      quantity: _quantity,
                      onIncrement: _increment,
                      onDecrement: _decrement,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontSize: 15)),
                    Text(
                      formatPrice(_product.price * _quantity),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 26),
            const Text(
              'You may also like',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = related[index];
                  return SizedBox(
                    width: 150,
                    child: ProductCard(
                      product: item,
                      onTap: () => _openRelated(item),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  onPressed: _orderOnWhatsApp,
                  icon: const Icon(Icons.chat_outlined, size: 20),
                  label: const Text('WhatsApp'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  onPressed: _addToCart,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                  label: const Text('Add to cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
