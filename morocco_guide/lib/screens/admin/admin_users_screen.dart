import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/app_texts.dart';
import '../../widgets/admin_access_denied_widget.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late final Future<bool> _adminCheckFuture;
  
  @override
  void initState() {
    super.initState();
    _adminCheckFuture = ApiService.isAdmin();
  }

  @override
  Widget build(BuildContext context) {
    if (!ApiService.isReady) {
      return Scaffold(
        appBar: AppBar(title: Text(AppTexts.t('adminDashboard'))),
        body: const Center(child: Text('API non configuree')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('manageUsers'))),
      body: FutureBuilder<bool>(
        future: _adminCheckFuture,
        builder: (ctx, adminSnap) {
          if (adminSnap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (adminSnap.hasError) {
            return AdminAccessDeniedWidget(
              title: "Erreur d'acces",
              message: "Une erreur s'est produite lors de la verification de votre acces.\n\n${adminSnap.error}",
            );
          }
          if (adminSnap.data != true) {
            return const AdminAccessDeniedWidget();
          }

          return StreamBuilder<List<AppUser>>(
            stream: ApiService.streamUsers(),
            builder: (ctx, snap) {
              if (snap.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 56, color: Colors.red),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Erreur chargement utilisateurs\n${snap.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.go('/admin/users'),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                );
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final users = (snap.data ?? <AppUser>[]).toList();
              if (users.isEmpty) {
                return const Center(child: Text('Aucun utilisateur'));
              }

              users.sort((a, b) {
                final an = a.name.trim().toLowerCase();
                final bn = b.name.trim().toLowerCase();
                if (an.isEmpty && bn.isNotEmpty) return 1;
                if (bn.isEmpty && an.isNotEmpty) return -1;
                return an.compareTo(bn);
              });

              final meUid = ApiService.currentUser?.uid;
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: users.length,
                itemBuilder: (ctx, i) {
                  final u = users[i];
                  final isMe = meUid != null && u.id == meUid;
                  final displayName = (u.name.trim().isNotEmpty) ? u.name.trim() : u.email;
                  final initials = displayName.isNotEmpty
                      ? displayName
                          .trim()
                          .split(RegExp(r'\s+'))
                          .where((w) => w.isNotEmpty)
                          .map((w) => w[0].toUpperCase())
                          .take(2)
                          .join()
                      : '?';
                  final role = (u.role == 'admin') ? 'admin' : 'visitor';

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isMe)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text('(vous)', style: TextStyle(color: Colors.grey)),
                            ),
                        ],
                      ),
                      subtitle: Text(u.email),
                      trailing: SizedBox(
                        width: 120,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            DropdownButton<String>(
                              value: role,
                              underline: const SizedBox.shrink(),
                              items: const [
                                DropdownMenuItem(value: 'visitor', child: Text('Visiteur')),
                                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                              ],
                              onChanged: (v) async {
                                if (v == null || v == role) return;
                                final messenger = ScaffoldMessenger.of(context);
                                final error = await ApiService.setUserRole(u.id, v);
                                if (!context.mounted) return;
                                if (error != null) {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(error), backgroundColor: Colors.red),
                                  );
                                  return;
                                }
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Role mis a jour')),
                                );
                              },
                            ),
                            if (!isMe)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Supprimer l utilisateur?'),
                                      content: Text('Êtes-vous sûr de vouloir supprimer $displayName?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                          child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm != true) return;
                                  if (!context.mounted) return;
                                  final messenger = ScaffoldMessenger.of(context);
                                  final error = await ApiService.deleteUser(u.id);
                                  if (!context.mounted) return;
                                  if (error != null) {
                                    messenger.showSnackBar(
                                      SnackBar(content: Text(error), backgroundColor: Colors.red),
                                    );
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
