import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_image_storage.dart';
import '../theme/app_theme.dart';

/// Product photo loaded from assets, memory, network, or local storage,
/// with a friendly fallback if it is missing.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.fit = BoxFit.cover});

  final Product product;
  final BoxFit fit;

  Widget _fallback(BuildContext context, Object error, StackTrace? stackTrace) {
    return Container(
      color: AppColors.beige,
      alignment: Alignment.center,
      child: const Icon(Icons.diamond_outlined, size: 36, color: AppColors.gold),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Prefer raw bytes when available (immediate camera/gallery preview or web).
    final bytes = product.imageBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: 'Photo of ${product.name}',
        errorBuilder: _fallback,
      );
    }

    final path = product.imagePath;
    if (path.isEmpty) {
      return _fallback(context, 'Missing image path', null);
    }

    // 2. Bundled asset images for default collection items.
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: 'Photo of ${product.name}',
        errorBuilder: _fallback,
      );
    }

    // 3. Remote or browser blob URLs.
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:')) {
      return Image.network(
        path,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: 'Photo of ${product.name}',
        errorBuilder: _fallback,
      );
    }

    // 4. Local file path saved on native device storage by Admin.
    return ProductImageStorage.buildFileImage(
      path,
      fit: fit,
      errorBuilder: _fallback,
    );
  }
}
