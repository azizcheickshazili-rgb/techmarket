# TechMarket 🖥️

Application Flutter de vente d'objets informatiques (ordinateurs, composants,
périphériques, écrans, accessoires), construite avec **Riverpod** pour la
gestion d'état et une architecture en couches.

## ✅ Cahier des charges couvert

- **Catalogue produits** filtrable par catégorie, triable (prix, nom, note)
  et cherchable par nom/marque.
- **Panier** : ajout, suppression, modification de quantité, total calculé,
  simulation de commande.
- **Favoris** persistés localement (`shared_preferences`), survivent au
  redémarrage de l'app.
- **Écran de profil** utilisateur mocké (avatar, commandes récentes, toggle
  thème clair/sombre).
- **Chargement asynchrone** du catalogue via `AsyncValue` (`FutureProvider`),
  avec gestion complète des états **chargement / erreur / données**.
  Un bouton 🐞 dans l'AppBar du catalogue permet de **simuler une erreur
  réseau** à la demande pour démontrer le `ErrorView` + le bouton
  "Réessayer" sans dépendre du hasard.
- **Architecture en couches** : `models/` (données pures) → `data/`
  (accès aux données / fausse API) → `providers/` (état, Riverpod) →
  `screens/` + `widgets/` (UI), sans logique métier dans les widgets.
- **Au moins 5 providers distincts** : voir le tableau ci-dessous (il y en
  a en réalité 10).
- **Bonus — animation** : bouton "Ajouter au panier" avec rebond élastique,
  icône qui se transforme en coche, et badge `+1` qui s'envole et
  s'estompe (`lib/widgets/add_to_cart_button.dart`) ; badge du panier qui
  "rebondit" à chaque changement de quantité
  (`lib/widgets/cart_badge.dart`).
- **Identité visuelle sur mesure** : thème Material 3 personnalisé (fond
  bleu nuit, accent cyan, police Space Grotesk via `google_fonts`), pensé
  pour ne pas ressembler au thème Material par défaut.

## 🏗️ Architecture

```
lib/
├── main.dart                  # Point d'entrée, ProviderScope, MaterialApp
├── theme/
│   └── app_theme.dart         # Palette + ThemeData clair/sombre
├── models/                    # Classes de données pures (aucune dépendance Flutter/Riverpod)
│   ├── product.dart
│   ├── cart_item.dart
│   └── user_profile.dart
├── data/
│   └── product_repository.dart# Simule un appel réseau + gestion d'erreur
├── providers/                 # Toute la logique d'état (Riverpod)
│   ├── products_provider.dart
│   ├── cart_provider.dart
│   ├── favorites_provider.dart
│   ├── filter_provider.dart
│   ├── filtered_products_provider.dart
│   └── profile_provider.dart
├── screens/                   # Un widget par écran, orchestrent les providers
│   ├── home_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── favorites_screen.dart
│   └── profile_screen.dart
└── widgets/                   # Composants réutilisables, sans logique métier
    ├── product_card.dart
    ├── add_to_cart_button.dart   # BONUS animation
    ├── cart_badge.dart           # BONUS animation
    ├── filter_sort_bar.dart
    └── state_views.dart          # Loading / Error / Empty
```

## 🔌 Les providers, en détail

| Provider | Type | Rôle |
|---|---|---|
| `productRepositoryProvider` | `Provider` | Injecte l'instance du repository |
| `simulateErrorProvider` | `StateProvider<bool>` | Force une erreur réseau à la demande (démo) |
| `productsProvider` | `FutureProvider<List<Product>>` | Catalogue asynchrone, expose `AsyncValue` |
| `categoriesProvider` | `Provider<List<String>>` | Catégories dérivées du catalogue |
| `cartProvider` | `StateNotifierProvider<CartNotifier, List<CartItem>>` | État du panier |
| `cartCountProvider` / `cartTotalProvider` | `Provider` | Compteur / total dérivés du panier |
| `favoritesProvider` | `StateNotifierProvider<FavoritesNotifier, Set<String>>` | Favoris, persistés avec `SharedPreferences` |
| `categoryFilterProvider` | `StateProvider<String?>` | Catégorie sélectionnée |
| `sortOptionProvider` | `StateProvider<SortOption>` | Critère de tri actif |
| `searchQueryProvider` | `StateProvider<String>` | Texte de recherche |
| `filteredProductsProvider` | `Provider<AsyncValue<List<Product>>>` | Combine catalogue + filtres + tri + recherche |
| `userProfileProvider` | `Provider<UserProfile>` | Profil mocké |
| `themeModeProvider` | `StateProvider<ThemeMode>` | Thème clair/sombre |

## 🧪 Tests

`test/widget_test.dart` vérifie que l'application démarre, affiche l'état
de chargement puis le catalogue et la barre de navigation.

```bash
flutter test
```

## 🚀 CI/CD

Le workflow `.github/workflows/build.yml` s'exécute à chaque push sur
`main` : analyse statique, tests, puis build d'un **APK release**
téléchargeable directement depuis l'onglet **Actions** du dépôt GitHub
(section *Artifacts*) — pratique pour tester l'app sur téléphone sans
PC ni émulateur.

## 📦 Données

Le catalogue est mocké dans `assets/products.json` (20 produits répartis
sur 6 catégories). Les images sont des placeholders générés
dynamiquement (`placehold.co`) reprenant la palette de l'app — assez
pour visualiser l'UI sans dépendre d'un vrai service d'images.
