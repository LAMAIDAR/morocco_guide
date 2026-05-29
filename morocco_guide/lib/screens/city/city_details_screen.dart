import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/place.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/app_texts.dart';

class CityDetailsScreen extends StatelessWidget {
  final String cityId;
  const CityDetailsScreen({super.key, required this.cityId});

  static const Set<String> _trainCities = {
    'Marrakech',
    'Casablanca',
    'Rabat',
    'Tanger',
    'Fès',
    'Meknès',
    'El Jadida',
    'Asilah',
    'Oujda',
  };

  bool _hasTrain(City city) => _trainCities.contains(city.name);

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  String _bookingUrlFor(City city) {
    final query = Uri.encodeComponent('${city.name}, Morocco');
    return 'https://www.booking.com/searchresults.html?ss=$query';
  }

  String _busUrlFor(City city) {
    final query = Uri.encodeComponent('bus ${city.name} Morocco');
    return 'https://www.google.com/search?q=$query';
  }

  String _indriveUrlFor(City city) {
    final query = Uri.encodeComponent('inDrive ${city.name} Morocco');
    return 'https://www.google.com/search?q=$query';
  }

  String _typeLabel(PlaceType t) {
    switch (t) {
      case PlaceType.monument:   return 'Monuments';
      case PlaceType.restaurant: return 'Restaurants';
      case PlaceType.hotel:      return 'Hôtels';
      case PlaceType.cafe:       return 'Cafés';
      case PlaceType.activite:   return 'Activités';
      case PlaceType.mall:       return 'Malls';
      case PlaceType.salon:      return 'Salons';
      case PlaceType.guichet:    return 'Banques';
      case PlaceType.gym:        return 'Gyms';
      case PlaceType.terrain:    return 'Terrains';
      case PlaceType.musee:      return 'Musées';
      case PlaceType.bar:        return 'Bars';
      case PlaceType.disco:      return 'Discothèques';
      case PlaceType.mosquee:    return 'Mosquées';
      case PlaceType.hopital:    return 'Hôpitaux';
      case PlaceType.pharmacie:  return 'Pharmacies';
      case PlaceType.police:     return 'Police';
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<City>>(
      stream: DataService.streamCities(),
      builder: (ctx, citySnap) {
        final cities = citySnap.data ?? <City>[];
        final city = cities.where((c) => c.id == cityId).toList().isNotEmpty
            ? cities.firstWhere((c) => c.id == cityId)
            : null;
        if (city == null) {
          return const Scaffold(body: Center(child: Text('Ville introuvable')));
        }
        return StreamBuilder<List<Place>>(
          stream: DataService.streamPlaces(),
          builder: (ctx, placeSnap) {
            final places = placeSnap.data ?? <Place>[];
            final cityPlaces = places.where((p) => p.cityId == cityId).toList();
            return DefaultTabController(
              length: PlaceType.values.length,
              child: Scaffold(
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => context.push('/map?cityId=$cityId'),
                  label: Text(AppTexts.t('map')),
                  icon: const Icon(Icons.map),
                ),
                body: NestedScrollView(
                  headerSliverBuilder: (ctx, _) => [
                    SliverAppBar(
                      expandedHeight: 220,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(city.name),
                        background: CachedNetworkImage(
                          imageUrl: city.imageUrl,
                          fit: BoxFit.cover,
                          placeholder:(c,u) => const Center(child:CircularProgressIndicator()),
                          errorWidget:(c,u,e) => const Icon(Icons.image),
                        ),
                      ),
                      bottom: TabBar(
                        isScrollable: true,
                        tabs: PlaceType.values.map((t) => Tab(text: _typeLabel(t))).toList(),
                      ),
                    ),
                  ],
                  body: TabBarView(children:
                    PlaceType.values.map((type) {
                      final filtered = cityPlaces.where((p) => p.type == type).toList();
                        if (filtered.isEmpty){
                        return Center(child: Text('Aucun ${_typeLabel(type)} disponible'));}
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, j) {
                          final p = filtered[j];
                          return GestureDetector(
                            onTap: () => context.push('/place/${p.id}'),
                            child: Card(
                              margin: const EdgeInsets.only(bottom:12),
                              shape: RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius:BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl:p.imageUrl, width:60, height:60, fit:BoxFit.cover,
                                    placeholder:(c,u) => const CircularProgressIndicator(),
                                    errorWidget:(c,u,e) => const Icon(Icons.image),
                                  ),
                                ),
                                title: Text(p.name, style:const TextStyle(fontWeight:FontWeight.bold)),
                                subtitle: Row(children: [
                                  const Icon(Icons.star, size:14, color:Colors.amber),
                                  Text(' ${p.rating}'),
                                ]),
                                trailing: const Icon(Icons.arrow_forward_ios, size:16),
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
                bottomNavigationBar: SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _hasTrain(city)
                                  ? () => _openExternal('https://www.oncf-voyages.ma/')
                                  : null,
                              icon: const Icon(Icons.train),
                              label: Text(_hasTrain(city) ? 'Réserver train ONCF' : 'Pas de train direct'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _openExternal(_bookingUrlFor(city)),
                              icon: const Icon(Icons.hotel),
                              label: const Text('Réserver hôtel'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openExternal(_busUrlFor(city)),
                              icon: const Icon(Icons.directions_bus),
                              label: const Text('Bus'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openExternal(_indriveUrlFor(city)),
                              icon: const Icon(Icons.local_taxi),
                              label: const Text('inDrive'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _hasTrain(city)
                            ? 'Train disponible pour cette ville via ONCF.'
                            : 'Pas de train direct ici, mais tu peux réserver hôtel, bus ou inDrive.',
                        style: const TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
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
  }
}