import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SortOption { defaultOrder, priceAsc, priceDesc, nameAsc, ratingDesc }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.defaultOrder:
        return 'Pertinence';
      case SortOption.priceAsc:
        return 'Prix croissant';
      case SortOption.priceDesc:
        return 'Prix décroissant';
      case SortOption.nameAsc:
        return 'Nom (A → Z)';
      case SortOption.ratingDesc:
        return 'Meilleures notes';
    }
  }
}

/// `null` signifie "toutes les catégories".
final categoryFilterProvider = StateProvider<String?>((ref) => null);

final sortOptionProvider = StateProvider<SortOption>((ref) {
  return SortOption.defaultOrder;
});

final searchQueryProvider = StateProvider<String>((ref) => '');
