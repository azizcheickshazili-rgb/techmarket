import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.darkSurfaceAlt,
                    backgroundImage: NetworkImage(profile.avatarUrl),
                  ),
                  const SizedBox(height: 12),
                  Text(profile.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text(profile.email, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.darkTextSecondary)),
                  const SizedBox(height: 4),
                  Text(profile.memberSince, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.darkTextSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Card(
              child: SwitchListTile(
                title: const Text('Thème sombre'),
                subtitle: const Text('Basculer entre mode clair et mode sombre'),
                value: themeMode == ThemeMode.dark,
                onChanged: (value) {
                  ref.read(themeModeProvider.notifier).state = value ? ThemeMode.dark : ThemeMode.light;
                },
                secondary: Icon(themeMode == ThemeMode.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
              ),
            ),
            const SizedBox(height: 20),
            Text('Commandes récentes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...profile.recentOrders.map(
              (order) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: AppColors.cyan),
                  title: Text(order, style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Déconnexion simulée — à connecter à une vraie authentification.')),
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}
