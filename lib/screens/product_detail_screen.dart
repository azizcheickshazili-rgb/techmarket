import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/add_to_cart_button.dart';
import '../widgets/state_views.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      body: productsAsync.when(
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(productsProvider),
        ),
        data: (products) {
          final product = products.where((p) => p.id == productId).firstOrNull;
          if (product == null) {
            return const EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Produit introuvable',
              subtitle: 'Ce produit n\'est plus disponible dans le catalogue.',
            );
          }

          final isFavorite = ref.watch(favoritesProvider).contains(product.id);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 320,
                actions: [
                  IconButton(
                    onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                    icon: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFavorite ? const Color(0xFFF87171) : null,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: AppColors.darkSurfaceAlt,
                      child: const Icon(Icons.devices_other_rounded, size: 64, color: AppColors.darkTextSecondary),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.brand.toUpperCase(),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.cyan,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              )),
                      const SizedBox(height: 4),
                      Text(product.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 18, color: AppColors.amber),
                          const SizedBox(width: 4),
                          Text('${product.rating}', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(width: 12),
                          Text(
                            product.inStock ? '${product.stock} en stock' : 'Rupture de stock',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: product.inStock ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${product.price.toStringAsFixed(2)} €',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 10),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                '${product.oldPrice!.toStringAsFixed(2)} €',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: AppColors.darkTextSecondary,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Description', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(product.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
                      const SizedBox(height: 20),
                      Text('Caractéristiques', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ...product.specs.map(
                        (spec) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.cyan),
                              const SizedBox(width: 8),
                              Expanded(child: Text(spec, style: Theme.of(context).textTheme.bodyMedium)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      AddToCartButton(
                        onAdd: () {
                          ref.read(cartProvider.notifier).add(product);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
