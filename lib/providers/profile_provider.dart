import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';

/// Profil affiché sur l'écran "Profil". Les données sont simulées
/// (aucun backend), comme demandé par le cahier des charges.
final userProfileProvider = Provider<UserProfile>((ref) {
  return const UserProfile(
    name: 'Cheick Sharif',
    email: 'cheick.dev@techmarket.app',
    avatarUrl: 'https://placehold.co/200x200/0f1729/38bdf8?text=CS',
    memberSince: 'Membre depuis janvier 2026',
    recentOrders: [
      'Commande #TM-1042 — SSD NVMe Falcon 2 To — Livrée',
      'Commande #TM-0987 — Clavier mécanique Orbit 65 — Livrée',
      'Commande #TM-0921 — Écran Horizon 27" QHD — Livrée',
    ],
  );
});

/// Thème clair/sombre, modifiable depuis l'écran Profil.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
