import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class CartScreen extends ConsumerWidget {
  final bool showBackButton;
  const CartScreen({super.key, this.showBackButton = false});

  Future<void> _confirmCheckout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la commande'),
        content: const Text(
          "Ceci est une simulation : aucun paiement réel n'est effectué. Confirmer la commande fictive ?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(cartProvider.notifier).clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.cyan),
              SizedBox(width: 10),
              Expanded(child: Text('Commande simulée avec succès. Merci pour votre achat !')),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
        automaticallyImplyLeading: showBackButton,
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              tooltip: 'Vider le panier',
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: cartItems.isEmpty
            ? const EmptyStateView(
                icon: Icons.shopping_cart_outlined,
                title: 'Votre panier est vide',
                subtitle: 'Ajoutez des produits depuis le catalogue pour les retrouver ici.',
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: cartItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    item.product.imageUrl,
                                    width: 64,
                                    height: 64,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) => Container(
                                      width: 64,
                                      height: 64,
                                      color: AppColors.darkSurfaceAlt,
                                      child: const Icon(Icons.devices_other_rounded, color: AppColors.darkTextSecondary),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text('${item.product.price.toStringAsFixed(2)} €',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.darkTextSecondary)),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          _QuantityButton(
                                            icon: Icons.remove_rounded,
                                            onTap: () => ref
                                                .read(cartProvider.notifier)
                                                .updateQuantity(item.product.id, item.quantity - 1),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12),
                                            child: Text('${item.quantity}', style: Theme.of(context).textTheme.bodyMedium),
                                          ),
                                          _QuantityButton(
                                            icon: Icons.add_rounded,
                                            onTap: () => ref
                                                .read(cartProvider.notifier)
                                                .updateQuantity(item.product.id, item.quantity + 1),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      onPressed: () => ref.read(cartProvider.notifier).remove(item.product.id),
                                      icon: const Icon(Icons.close_rounded, size: 20),
                                    ),
                                    Text('${item.subtotal.toStringAsFixed(2)} €',
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.darkBorder)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total', style: Theme.of(context).textTheme.titleMedium),
                              Text('${total.toStringAsFixed(2)} €',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _confirmCheckout(context, ref),
                              child: const Text('Passer la commande'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.darkBorder),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}
