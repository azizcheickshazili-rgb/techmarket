/// Représente un produit informatique du catalogue.
///
/// Ce modèle est une classe de données pure (aucune dépendance à Flutter
/// ni à Riverpod) : il appartient à la couche "données", séparée de la
/// couche UI et de la couche état, conformément à l'architecture en couches
/// du projet.
class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? oldPrice;
  final String description;
  final String imageUrl;
  final double rating;
  final int stock;
  final List<String> specs;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.oldPrice,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.stock,
    required this.specs,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      oldPrice: json['oldPrice'] != null
          ? (json['oldPrice'] as num).toDouble()
          : null,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      rating: (json['rating'] as num).toDouble(),
      stock: json['stock'] as int,
      specs: List<String>.from(json['specs'] as List),
    );
  }

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  bool get inStock => stock > 0;
}
