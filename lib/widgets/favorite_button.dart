import 'package:flutter/material.dart';

import '../state/shop_state.dart';
import '../theme/app_theme.dart';

/// Heart button that reacts to the shared favorites state.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId, this.onCard = false});

  final String productId;

  /// When true the button gets a soft white circle so it stays visible on photos.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShopState.instance,
      builder: (context, _) {
        final isFavorite = ShopState.instance.isFavorite(productId);
        final button = IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          visualDensity: VisualDensity.compact,
          iconSize: 22,
          onPressed: () => ShopState.instance.toggleFavorite(productId),
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? AppColors.heart : AppColors.brown,
          ),
        );
        if (!onCard) return button;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xCCFFFFFF),
            shape: BoxShape.circle,
          ),
          child: button,
        );
      },
    );
  }
}
