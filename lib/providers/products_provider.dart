import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

/// Instance unique du repository, injectée dans les autres providers.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

/// Interrupteur de debug : quand `true`, la prochaine récupération du
/// catalogue échoue volontairement, ce qui permet de démontrer l'état
/// d'erreur + le bouton "Réessayer" sans dépendre du hasard.
final simulateErrorProvider = StateProvider<bool>((ref) => false);

/// Provider asynchrone principal du catalogue.
///
/// Utilise `AsyncValue` (via FutureProvider) pour exposer nativement les
/// trois états : chargement, erreur et données, consommés dans l'UI avec
/// `.when(...)`.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  final shouldFail = ref.watch(simulateErrorProvider);
  return repository.fetchProducts(simulateError: shouldFail);
});

/// Liste des catégories disponibles, dérivée du catalogue chargé.
final categoriesProvider = Provider<List<String>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.maybeWhen(
    data: (products) {
      final categories = products.map((p) => p.category).toSet().toList();
      categories.sort();
      return categories;
    },
    orElse: () => <String>[],
  );
});
