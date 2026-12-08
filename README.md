# Orelle Bijoux - Flutter app

Mobile app for a gold jewelry boutique: browse, favorite, add to cart and send an order on WhatsApp.

## Requirements
- Flutter 3.35 or newer (uses `RadioGroup`). Check with `flutter --version`, update with `flutter upgrade`.

## Run
1. `flutter create orelle_bijoux`
2. Copy `lib/`, `assets/`, `test/`, `pubspec.yaml`, `analysis_options.yaml` from this folder into the new project (replace existing files).
3. `flutter pub get`
4. `flutter run`

## Before sending to the professor
Edit `lib/data/shop_info.dart` (WhatsApp number, phone, Instagram handle, city).
Replace the images in `assets/images/` with the boutique's real photos (same file names).

## Structure
- `lib/models/`   Product, CartItem, DeliveryMethod
- `lib/data/`     sample products, boutique info
- `lib/state/`    ShopState (favorites + cart, ChangeNotifier)
- `lib/services/` url_launcher wrapper (WhatsApp, Instagram, call, maps)
- `lib/screens/`  Home, ProductDetails, Favorites, Cart, Checkout, About
- `lib/widgets/`  ProductCard, CategoryChips, QuantitySelector, FavoriteButton, ...
- `lib/theme/`    colors and ThemeData
