import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/city.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';
import '../../services/api_service.dart';
import '../../services/app_texts.dart';import '../../widgets/admin_access_denied_widget.dart';
class AdminPlacesScreen extends StatefulWidget {
  const AdminPlacesScreen({super.key});
  
  @override
  State<AdminPlacesScreen> createState() => _AdminPlacesScreenState();
}

class _AdminPlacesScreenState extends State<AdminPlacesScreen> {
  late final Future<bool> _adminCheckFuture;
  
  @override
  void initState() {
    super.initState();
    _adminCheckFuture = ApiService.isAdmin();
  }

  Future<void> _delete(BuildContext context, Place place) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le lieu'),
        content: Text('Supprimer ${place.name} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    await DataService.deletePlace(place.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lieu supprime')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('managePlaces'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/places/new'),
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
            builder: (ctx, citySnap) {
              final cities = citySnap.data ?? <City>[];
              return StreamBuilder<List<Place>>(
                stream: DataService.streamPlaces(),
                builder: (ctx, snap) {
                  final places = snap.data ?? <Place>[];
                  if (places.isEmpty) {
                    return const Center(child: Text('Aucun lieu'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: places.length,
                    itemBuilder: (ctx, i) {
                      final place = places[i];
                      final match = cities.where((c) => c.id == place.cityId).toList();
                      final cityName = match.isNotEmpty ? match.first.name : place.cityId;
                      return Card(
                        child: ListTile(
                          title: Text(place.name),
                          subtitle: Text('$cityName · ${place.type.name}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => context.push('/admin/places/edit', extra: place),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _delete(context, place),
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
          );
        },
      ),
    );
  }
}
