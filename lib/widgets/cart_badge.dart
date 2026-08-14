import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

/// BONUS : icône panier avec badge qui "rebondit" à chaque changement
/// de quantité, pour donner un retour visuel immédiat sur l'ajout.
class CartBadge extends ConsumerWidget {
  final VoidCallback onTap;

  const CartBadge({super.key, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCountProvider);

    return IconButton(
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.amber,
        textColor: AppColors.darkBackground,
        label: TweenAnimationBuilder<double>(
          key: ValueKey(count),
          tween: Tween(begin: 0.6, end: 1.0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: Text('$count'),
          ),
        ),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
