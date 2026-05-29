import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/app_texts.dart';
import '../../widgets/admin_access_denied_widget.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final Stream<Map<String, dynamic>> _statsStream;
  late final Future<bool> _adminCheckFuture;

  @override
  void initState() {
    super.initState();
    _statsStream = ApiService.watchAdminStats();
    _adminCheckFuture = ApiService.isAdmin();
  }

  Future<void> _logout(BuildContext context) async {
    await ApiService.logout();
    if (context.mounted) {
      context.go('/login');
    }
  }

  Future<void> _sendPasswordReset(BuildContext context) async {
    final email = ApiService.currentUser?.email;
    if (email == null || email.isEmpty) return;
    final error = await ApiService.sendPasswordReset(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? AppTexts.t('emailSentReset'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _adminCheckFuture,
      builder: (ctx, snap) {
        final isAdmin = snap.data ?? false;
        if (!ApiService.isReady) {
          return Scaffold(
            appBar: AppBar(title: Text(AppTexts.t('adminDashboard'))),
            body: Center(child: Text(AppTexts.t('apiNotConfigured'))),
          );
        }
        if (!isAdmin) {
          return Scaffold(
            appBar: AppBar(title: Text(AppTexts.t('adminDashboard'))),
            body: const AdminAccessDeniedWidget(),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(AppTexts.t('adminDashboard'))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Statistics Section
              Text(AppTexts.t('statistics'), 
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 12),
              StreamBuilder<Map<String, dynamic>>(
                stream: _statsStream,
                builder: (ctx, statSnap) {
                  if (!statSnap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    );
                  }
                  final stats = statSnap.data ?? {};
                  return GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _statCard(
                        context,
                        icon: Icons.people,
                        label: AppTexts.t('totalUsers'),
                        value: '${stats['userCount'] ?? 0}',
                        color: Colors.blue,
                      ),
                      _statCard(
                        context,
                        icon: Icons.place,
                        label: AppTexts.t('totalPlaces'),
                        value: '${stats['placeCount'] ?? 0}',
                        color: Colors.green,
                      ),
                      _statCard(
                        context,
                        icon: Icons.rate_review,
                        label: AppTexts.t('totalReviews'),
                        value: '${stats['reviewCount'] ?? 0}',
                        color: Colors.orange,
                      ),
                      _statCard(
                        context,
                        icon: Icons.favorite,
                        label: AppTexts.t('totalFavorites'),
                        value: '${stats['totalFavorites'] ?? 0}',
                        color: Colors.red,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              
              // Management Section
              Text(AppTexts.t('manageUsers'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 12),
              
              Card(
                child: ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(AppTexts.t('logout')),
                  subtitle: Text(AppTexts.t('logoutAdmin')),
                  onTap: () => _logout(context),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_reset),
                  title: Text(AppTexts.t('resetPassword')),
                  subtitle: Text(AppTexts.t('resetLinkDesc')),
                  onTap: () => _sendPasswordReset(context),
                ),
              ),
              const SizedBox(height: 16),
              
              _tile(
                context,
                icon: Icons.people,
                title: AppTexts.t('manageUsers'),
                subtitle: AppTexts.t('manageUsersDesc'),
                color: Colors.indigo,
                route: '/admin/users',
              ),
              _tile(
                context,
                icon: Icons.location_city,
                title: AppTexts.t('manageCities'),
                subtitle: AppTexts.t('manageCitiesDesc'),
                color: AppTheme.primaryColor,
                route: '/admin/cities',
              ),
              _tile(
                context,
                icon: Icons.place,
                title: AppTexts.t('managePlaces'),
                subtitle: AppTexts.t('managePlacesDesc'),
                color: AppTheme.secondaryColor,
                route: '/admin/places',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            )),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext ctx, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String route,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () => ctx.push(route),
      ),
    );
  }
}
