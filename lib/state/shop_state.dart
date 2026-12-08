import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/products_data.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/product_image_storage.dart';

/// Shared, reactive state for the product catalog, favorites, and the cart.
///
/// Screens listen to it with [ListenableBuilder], so every screen
/// updates automatically when a product, favorite, or cart item changes.
class ShopState extends ChangeNotifier {
  ShopState._();

  static final ShopState instance = ShopState._();

  static const int maxQuantity = 10;
  static const String _customProductsKey = 'orelle_custom_products_v1';

  final List<Product> _customProducts = <Product>[];
  final Set<String> _favoriteIds = <String>{};
  final List<CartItem> _cart = <CartItem>[];

  // ---------- Catalog / Admin ----------

  /// Combined store catalog: admin-added products appear first so newly
  /// created pieces are immediately visible, followed by default items.
  List<Product> get allProducts =>
      List<Product>.unmodifiable([..._customProducts, ...products]);

  /// Only the products created through the Admin panel.
  List<Product> get customProducts =>
      List<Product>.unmodifiable(_customProducts);

  /// Loads saved custom products from SharedPreferences on app startup.
  Future<void> loadCustomProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_customProductsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      _customProducts
        ..clear()
        ..addAll(
          decoded
              .whereType<Map<String, dynamic>>()
              .map(Product.fromJson),
        );
      notifyListeners();
    } catch (_) {
      // Ignore storage read issues so the default catalog always loads.
    }
  }

  /// Serializes custom products to SharedPreferences for persistence across restarts.
  Future<void> _persistCustomProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_customProducts.map((p) => p.toJson()).toList());
      await prefs.setString(_customProductsKey, encoded);
    } catch (_) {
      // Ignore persistence failures (e.g., in widget tests without mocked prefs).
    }
  }

  /// Prepends a newly created product to the catalog and persists it.
  Future<void> addProduct(Product product) async {
    _customProducts.insert(0, product);
    notifyListeners();
    await _persistCustomProducts();
  }

  /// Replaces an existing custom product by id and cleans up replaced photo files.
  Future<void> updateProduct(Product updated) async {
    final index = _customProducts.indexWhere((p) => p.id == updated.id);
    if (index < 0) return;
    final previous = _customProducts[index];
    _customProducts[index] = updated;
    if (previous.imagePath != updated.imagePath) {
      await ProductImageStorage.deleteSavedImage(previous.imagePath);
    }
    notifyListeners();
    await _persistCustomProducts();
  }

  /// Deletes a custom product, clears it from favorites/cart, and deletes its photo file.
  Future<void> removeProduct(String productId) async {
    final index = _customProducts.indexWhere((p) => p.id == productId);
    if (index < 0) return;
    final removed = _customProducts.removeAt(index);
    _favoriteIds.remove(productId);
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
    await ProductImageStorage.deleteSavedImage(removed.imagePath);
    await _persistCustomProducts();
  }

  /// Clears in-memory state between automated tests.
  @visibleForTesting
  void resetForTest() {
    _customProducts.clear();
    _favoriteIds.clear();
    _cart.clear();
    notifyListeners();
  }

  // ---------- Favorites ----------

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  /// Adds or removes a favorite. Returns true if the product is now a favorite.
  bool toggleFavorite(String productId) {
    final added = _favoriteIds.add(productId);
    if (!added) {
      _favoriteIds.remove(productId);
    }
    notifyListeners();
    return added;
  }

  List<Product> get favorites =>
      allProducts.where((p) => _favoriteIds.contains(p.id)).toList();

  int get favoritesCount => _favoriteIds.length;

  // ---------- Cart ----------

  List<CartItem> get cartItems => List<CartItem>.unmodifiable(_cart);

  bool get isCartEmpty => _cart.isEmpty;

  int get cartCount => _cart.fold<int>(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      _cart.fold<double>(0, (sum, item) => sum + item.subtotal);

  void addToCart(Product product, {int quantity = 1}) {
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final item = _cart[index];
      item.quantity = (item.quantity + quantity).clamp(1, maxQuantity).toInt();
    } else {
      _cart.add(CartItem(
        product: product,
        quantity: quantity.clamp(1, maxQuantity).toInt(),
      ));
    }
    notifyListeners();
  }

  /// Changes a quantity by [delta]; the item is removed when it reaches 0.
  void changeQuantity(String productId, int delta) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    final item = _cart[index];
    final newQuantity = item.quantity + delta;
    if (newQuantity <= 0) {
      _cart.removeAt(index);
    } else if (newQuantity <= maxQuantity) {
      item.quantity = newQuantity;
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  /// Puts back an item that was just removed (used by the "Undo" action).
  void restoreItem(CartItem item) {
    final exists = _cart.any((c) => c.product.id == item.product.id);
    if (!exists) {
      _cart.add(item);
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}
