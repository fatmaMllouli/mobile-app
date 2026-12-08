import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../data/shop_info.dart';
import '../models/product.dart';
import '../services/launcher_service.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../widgets/badge_icon_button.dart';
import '../widgets/category_chips.dart';
import '../widgets/instagram_icon.dart';
import '../widgets/product_card.dart';
import 'about_screen.dart';
import 'admin_screen.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'product_details_screen.dart';

/// Main screen: search, category filters and the product grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filters the live catalog by selected category chip and search text.
  List<Product> get _filteredProducts {
    return ShopState.instance.allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesQuery =
          product.name.toLowerCase().contains(_query.trim().toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// Opens the detailed view for the tapped jewelry piece.
  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  /// Navigates to the saved favorites list.
  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  /// Navigates to the shopping cart screen.
  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
  }

  /// Navigates to the boutique information and contact screen.
  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AboutScreen()),
    );
  }

  /// Navigates to the Admin catalog management screen.
  void _openAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hide the banner while the keyboard is open so the layout never overflows.
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      // Top toolbar (AppBar):
      // - Left (leading): About boutique icon + Boutique Admin icon.
      // - Center (title): Brand name wrapped in FittedBox so it never truncates.
      // - Right (actions): Live Favorites and Cart counters listening to ShopState.
      appBar: AppBar(
        leadingWidth: 88,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'About the boutique',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.info_outline),
              onPressed: _openAbout,
            ),
            IconButton(
              tooltip: 'Boutique admin',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: _openAdmin,
            ),
          ],
        ),
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('ORELLE BIJOUX'),
        ),
        actions: [
          // Rebuild the toolbar badge counts automatically when favorites or cart change.
          ListenableBuilder(
            listenable: ShopState.instance,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BadgeIconButton(
                    icon: Icons.favorite_border,
                    count: ShopState.instance.favoritesCount,
                    tooltip: 'Favorites',
                    onPressed: _openFavorites,
                  ),
                  BadgeIconButton(
                    icon: Icons.shopping_bag_outlined,
                    count: ShopState.instance.cartCount,
                    tooltip: 'Cart',
                    onPressed: _openCart,
                  ),
                  const SizedBox(width: 4),
                ],
              );
            },
          ),
        ],
      ),
      // Rebuild automatically whenever products, favorites, or cart items change.
      body: ListenableBuilder(
        listenable: ShopState.instance,
        builder: (context, _) {
          final items = _filteredProducts;
          return LayoutBuilder(
            builder: (context, constraints) {
              // Adapt grid columns responsively for phones (2), tablets (3), and desktop (4).
              final width = constraints.maxWidth;
              final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);

              // Single unified scroll view so swiping anywhere scrolls the entire page.
              return CustomScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (!keyboardOpen)
                    const SliverToBoxAdapter(child: _WelcomeBanner()),
                  // Search input bar.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search gold jewelry',
                          prefixIcon: const Icon(Icons.search, color: AppColors.brown),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          filled: true,
                          fillColor: AppColors.beige,
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CategoryChips(
                      categories: categories,
                      selected: _selectedCategory,
                      onSelected: (value) => setState(() => _selectedCategory = value),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                      child: Text(
                        'Tap to view  ·  Double-tap for favorite  ·  Long-press to add to cart',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppColors.mutedBrown),
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text('No jewelry found. Try another search.'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.74,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = items[index];
                            return ProductCard(
                              product: product,
                              onTap: () => _openProduct(product),
                            );
                          },
                          childCount: items.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Soft welcome banner with the brand monogram and Instagram shortcut.
class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  /// Opens the boutique's Instagram link via LauncherService (url_launcher).
  /// Shows a friendly snackbar if no app/browser can handle the URL.
  Future<void> _openInstagram(BuildContext context) async {
    final opened = await LauncherService.openInstagram();
    if (!context.mounted) return;
    if (!opened) {
      showMessage(context, 'Could not open Instagram on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.babyPink, AppColors.beige],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                semanticLabel: 'Orelle Bijoux logo',
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.diamond_outlined,
                  size: 40,
                  color: AppColors.gold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'New collection',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    ShopInfo.tagline,
                    style: TextStyle(fontSize: 12, color: AppColors.mutedBrown),
                  ),
                  const SizedBox(height: 10),
                  // Elevated Instagram link pill with gradient icon badge.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldDark.withValues(alpha: 0.14),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: BorderSide(
                          color: AppColors.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openInstagram(context),
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(6, 5, 10, 5),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InstagramBadge(size: 24),
                              SizedBox(width: 8),
                              Text(
                                '@${ShopInfo.instagramHandle}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brown,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 11,
                                color: AppColors.goldDark,
                              ),
                            ],
                          ),
                        ),
                      ),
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
