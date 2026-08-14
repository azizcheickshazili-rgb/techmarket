import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/product.dart';

/// Simule une source de données distante (fausse API) en chargeant un
/// catalogue JSON local. Toute la logique d'accès aux données est isolée
/// ici, à l'écart des widgets et des providers.
class ProductRepository {
  /// Charge le catalogue produits.
  ///
  /// [simulateError] permet de forcer volontairement une erreur réseau,
  /// afin de démontrer (et tester manuellement) la gestion des états
  /// d'erreur dans l'interface, via l'interrupteur "Simuler une erreur"
  /// de l'écran d'accueil.
  Future<List<Product>> fetchProducts({bool simulateError = false}) async {
    // Latence réseau simulée pour rendre l'état "chargement" visible.
    await Future.delayed(const Duration(milliseconds: 900));

    if (simulateError) {
      throw const ProductRepositoryException(
        'Impossible de récupérer le catalogue. Vérifiez votre connexion et réessayez.',
      );
    }

    try {
      final raw = await rootBundle.loadString('assets/products.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ProductRepositoryException(
        'Le catalogue est illisible ou corrompu ($e).',
      );
    }
  }
}

/// Exception métier dédiée, affichée telle quelle dans l'UI d'erreur.
class ProductRepositoryException implements Exception {
  final String message;
  const ProductRepositoryException(this.message);

  @override
  String toString() => message;
}
