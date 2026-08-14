import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import 'filter_provider.dart';
import 'products_provider.dart';

/// Combine `productsProvider` (asynchrone) avec les critères de filtrage,
/// de recherche et de tri. Le résultat reste une `AsyncValue`, ce qui
/// permet à l'UI de continuer à gérer chargement/erreur/données de façon
/// uniforme, sans dupliquer cette logique.
final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final category = ref.watch(categoryFilterProvider);
  final sort = ref.watch(sortOptionProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return productsAsync.whenData((products) {
    var filtered = products.where((product) {
      final matchesCategory = category == null || product.category == category;
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (sort) {
      case SortOption.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAsc:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.ratingDesc:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.defaultOrder:
        break;
    }

    return filtered;
  });
});
