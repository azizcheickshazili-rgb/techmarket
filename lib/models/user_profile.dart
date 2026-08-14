/// Profil utilisateur simulé (mock) affiché sur l'écran Profil.
class UserProfile {
  final String name;
  final String email;
  final String avatarUrl;
  final String memberSince;
  final List<String> recentOrders;

  const UserProfile({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.memberSince,
    required this.recentOrders,
  });
}
