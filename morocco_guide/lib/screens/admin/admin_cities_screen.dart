import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/api_service.dart';
import '../../services/app_texts.dart';
import '../../widgets/admin_access_denied_widget.dart';

class AdminCitiesScreen extends StatefulWidget {
  const AdminCitiesScreen({super.key});
  
  @override
  State<AdminCitiesScreen> createState() => _AdminCitiesScreenState();
}

class _AdminCitiesScreenState extends State<AdminCitiesScreen> {
  late final Future<bool> _adminCheckFuture;
  
  @override
  void initState() {
    super.initState();
    _adminCheckFuture = ApiService.isAdmin();
  }

  Future<void> _delete(BuildContext context, City city) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la ville'),
        content: Text('Supprimer ${city.name} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    await DataService.deleteCity(city.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ville supprimee')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('manageCities'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/cities/new'),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<bool>(
        future: _adminCheckFuture,
        builder: (ctx, adminSnap) {
          if (adminSnap.hasError) {
            return AdminAccessDeniedWidget(
              title: "Erreur d'acces",
              message: "Une erreur s'est produite lors de la verification de votre acces.\n\n${adminSnap.error}",
            );
          }
          if (adminSnap.data != true) {
            return const AdminAccessDeniedWidget();
          }
          return StreamBuilder<List<City>>(
            stream: DataService.streamCities(),
            builder: (ctx, snap) {
              final cities = snap.data ?? <City>[];
              if (cities.isEmpty) {
                return const Center(child: Text('Aucune ville'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: cities.length,
                itemBuilder: (ctx, i) {
                  final city = cities[i];
                  return Card(
                    child: ListTile(
                      title: Text(city.name),
                      subtitle: Text(city.region),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => context.push('/admin/cities/edit', extra: city),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _delete(context, city),
                          ),
                        ],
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
