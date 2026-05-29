import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';
import '../../models/place.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/app_texts.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  PlaceType? _type;

  List<Place> _items(List<Place> places) {
    var list = places.where((p) => p.rating >= 4.0).toList();
    if (_type != null) list = list.where((p) => p.type == _type).toList();
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('guide'))),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, citySnap) {
          final cities = citySnap.data ?? <City>[];
          return StreamBuilder<List<Place>>(
            stream: DataService.streamPlaces(),
            builder: (ctx, placeSnap) {
              final places = placeSnap.data ?? <Place>[];
              final items = _items(places);
              return Column(
                children: [
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(children: [
                      _chip('Tous', null),
                      _chip('Monuments', PlaceType.monument),
                      _chip('Restaurants', PlaceType.restaurant),
                      _chip('Hotels', PlaceType.hotel),
                      _chip('Cafes', PlaceType.cafe),
                      _chip('Activités', PlaceType.activite),
                      _chip('Malls', PlaceType.mall),
                      _chip('Salons', PlaceType.salon),
                      _chip('Banques', PlaceType.guichet),
                      _chip('Gyms', PlaceType.gym),
                      _chip('Terrains', PlaceType.terrain),
                      _chip('Musées', PlaceType.musee),
                      _chip('Bars', PlaceType.bar),
                      _chip('Discothèques', PlaceType.disco),
                      _chip('Mosquées', PlaceType.mosquee),
                      _chip('Hôpitaux', PlaceType.hopital),
                      _chip('Pharmacies', PlaceType.pharmacie),
                      _chip('Police', PlaceType.police),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(child: Text('Aucune recommandation'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: items.length,
                            itemBuilder: (ctx, i) {
                              final p = items[i];
                              final match = cities.where((c) => c.id == p.cityId).toList();
                              final cityName = match.isNotEmpty ? match.first.name : p.cityId;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  onTap: () => context.push('/place/${p.id}'),
                                  leading: const Icon(Icons.star, color: Colors.amber),
                                  title: Text(p.name),
                                  subtitle: Text('$cityName · ${p.type.name}'),
                                  trailing: Text(p.rating.toStringAsFixed(1)),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _chip(String label, PlaceType? type) {
    final selected = _type == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _type = selected ? null : type),
        selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      ),
    );
  }
}
