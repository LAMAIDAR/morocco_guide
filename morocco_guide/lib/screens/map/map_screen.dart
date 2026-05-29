import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';
import '../../services/app_texts.dart';
import '../../models/place.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  final String? placeId;
  final String? cityId;
  const MapScreen({super.key, this.placeId, this.cityId});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

bool _hasValidCoords(double lat, double lng) => lat != 0.0 && lng != 0.0;

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  LatLng _center = const LatLng(31.7917, -7.0926); // Centre du Maroc
  Place? _selectedPlace;
  PlaceType? _filterType;
  String? _filterCityId;
  bool _focusApplied = false;
  List<City> _cities = []; // ✅ stocker les cities pour y accéder dans _cityChip

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placeId != widget.placeId || oldWidget.cityId != widget.cityId) {
      _focusApplied = false;
      _selectedPlace = null;
      _filterCityId = widget.cityId;
      _filterType = null;
    }
  }

  List<Place> _filteredPlaces(List<Place> places) {
    var list = places.toList();
    if (_filterCityId != null) {
      list = list.where((p) => p.cityId == _filterCityId).toList();
    }
    if (_filterType != null) {
      list = list.where((p) => p.type == _filterType).toList();
    }
    return list;
  }

  void _applyInitialFocus(List<Place> places, List<City> cities) {
    if (_focusApplied) return;

    // Cas 1 : focus sur un place précis
    final placeId = widget.placeId;
    if (placeId != null) {
      final place = places.where((p) => p.id == placeId).firstOrNull;
      if (place != null) {
        _selectedPlace = place;
        _filterCityId = place.cityId;
        final hasCoords = (place.lat != 0 || place.lng != 0);
        if (hasCoords) {
          _center = LatLng(place.lat, place.lng);
        } else {
          final city = _resolveCity(place.cityId, cities);
          if (city != null && (city.lat != 0 || city.lng != 0)) {
            _center = LatLng(city.lat, city.lng);
          }
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(_center, 15);
        });
        _focusApplied = true;
        return;
      }
      return;
    }

    // Cas 2 : focus sur une ville précise
    final cityId = widget.cityId;
    if (cityId != null) {
      final city = _resolveCity(cityId, cities);
      if (city != null && (city.lat != 0 || city.lng != 0)) {
        _filterCityId = cityId;
        _center = LatLng(city.lat, city.lng);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(_center, 12);
        });
        _focusApplied = true;
        return;
      }
      return;
    }

    // Cas 3 : ouverture normale → zoom sur tout le Maroc
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(const LatLng(31.7917, -7.0926), 5.5);
    });
    _focusApplied = true;
  }

  City? _resolveCity(String cityId, List<City> cities) {
    return cities.where((c) => c.id == cityId).firstOrNull;
  }

  Color _markerColor(PlaceType t) {
    switch (t) {
      case PlaceType.monument:   return AppTheme.primaryColor;
      case PlaceType.restaurant: return Colors.orange;
      case PlaceType.hotel:      return Colors.blue;
      case PlaceType.cafe:       return AppTheme.secondaryColor;
      case PlaceType.activite:   return Colors.green;
      case PlaceType.mall:       return Colors.purple;
      case PlaceType.salon:      return Colors.pink;
      case PlaceType.guichet:    return Colors.indigo;
      case PlaceType.gym:        return Colors.orange;
      case PlaceType.terrain:    return Colors.lightGreen;
      case PlaceType.musee:      return Colors.brown;
      case PlaceType.bar:        return Colors.amber;
      case PlaceType.disco:      return Colors.deepPurple;
      case PlaceType.mosquee:    return Colors.teal;
      case PlaceType.hopital:    return Colors.red;
      case PlaceType.pharmacie:  return Colors.green;
      case PlaceType.police:     return Colors.blue;
    }
  }

  IconData _markerIcon(PlaceType t) {
    switch (t) {
      case PlaceType.monument:   return Icons.account_balance;
      case PlaceType.restaurant: return Icons.restaurant;
      case PlaceType.hotel:      return Icons.hotel;
      case PlaceType.cafe:       return Icons.local_cafe;
      case PlaceType.activite:   return Icons.event;
      case PlaceType.mall:       return Icons.shopping_bag;
      case PlaceType.salon:      return Icons.content_cut;
      case PlaceType.guichet:    return Icons.account_balance;
      case PlaceType.gym:        return Icons.fitness_center;
      case PlaceType.terrain:    return Icons.sports_soccer;
      case PlaceType.musee:      return Icons.museum;
      case PlaceType.bar:        return Icons.local_bar;
      case PlaceType.disco:      return Icons.nightlife;
      case PlaceType.mosquee:    return Icons.mosque;
      case PlaceType.hopital:    return Icons.local_hospital;
      case PlaceType.pharmacie:  return Icons.local_pharmacy;
      case PlaceType.police:     return Icons.local_police;
    }
  }

  Future<void> _goToMyLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return;
    }
    final pos = await Geolocator.getCurrentPosition();
    setState(() => _center = LatLng(pos.latitude, pos.longitude));
    _mapController.move(_center, 14);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.t('map')),
        actions: [
          IconButton(
            icon: const Icon(Icons.near_me),
            onPressed: () => context.push('/nearby'),
          ),
        ],
      ),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, citySnap) {
          final cities = citySnap.data ?? <City>[];
          _cities = cities; // ✅ mise à jour de la liste locale
          return StreamBuilder<List<Place>>(
            stream: DataService.streamPlaces(),
            builder: (ctx, placeSnap) {
              final places = placeSnap.data ?? <Place>[];
              _applyInitialFocus(places, cities);
              final filtered = _filteredPlaces(places);
              return Stack(children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 5.5, // ✅ zoom national au démarrage
                    onTap: (_, p) => setState(() => _selectedPlace = null),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.moroccoguide',
                    ),
                    MarkerLayer(
                      markers: [
                        // Marqueurs des villes (visibles quand pas de filtre ville)
                        if (_filterCityId == null)
                          ...cities.where((c) => _hasValidCoords(c.lat, c.lng)).map((city) =>
                            Marker(
                              point: LatLng(city.lat, city.lng),
                              width: 55,
                              height: 55,
                              child: GestureDetector(
                                onTap: () {
                                  // ✅ clic sur marqueur ville = sélectionner cette ville
                                  setState(() => _filterCityId = city.id);
                                  _mapController.move(LatLng(city.lat, city.lng), 12.5);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.indigo,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.indigo.withValues(alpha: 0.3),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.location_city, color: Colors.white, size: 24),
                                ),
                              ),
                            ),
                          ),
                        // Marqueurs des places filtrées
                        ...filtered.where((p) => _hasValidCoords(p.lat, p.lng)).map((place) =>
                          Marker(
                            point: LatLng(place.lat, place.lng),
                            width: 40,
                            height: 40,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedPlace = place),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _markerColor(place.type),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: Icon(_markerIcon(place.type), color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Chips de filtre (type + ville)
                Positioned(
                  top: 8, left: 8, right: 8,
                  child: Column(
                    children: [
                      // ── Filtre par type ──
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _filterChip('Tous', null),
                          _filterChip('Monuments', PlaceType.monument),
                          _filterChip('Restaurants', PlaceType.restaurant),
                          _filterChip('Hôtels', PlaceType.hotel),
                          _filterChip('Cafés', PlaceType.cafe),
                          _filterChip('Malls', PlaceType.mall),
                          _filterChip('Salons', PlaceType.salon),
                          _filterChip('Banques', PlaceType.guichet),
                          _filterChip('Gyms', PlaceType.gym),
                          _filterChip('Terrains', PlaceType.terrain),
                          _filterChip('Musées', PlaceType.musee),
                          _filterChip('Bars', PlaceType.bar),
                          _filterChip('Discothèques', PlaceType.disco),
                          _filterChip('Mosquées', PlaceType.mosquee),
                          _filterChip('Hôpitaux', PlaceType.hopital),
                          _filterChip('Pharmacies', PlaceType.pharmacie),
                          _filterChip('Police', PlaceType.police),
                        ]),
                      ),
                      const SizedBox(height: 6),
                      // ── Filtre par ville ──
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _cityChip('Toutes les villes', null),
                          ...cities.map((c) => _cityChip(c.name, c.id)),
                        ]),
                      ),
                    ],
                  ),
                ),

                // Bouton ma position
                Positioned(
                  bottom: _selectedPlace != null ? 200 : 16,
                  right: 16,
                  child: FloatingActionButton(
                    backgroundColor: AppTheme.primaryColor,
                    onPressed: _goToMyLocation,
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ),

                // Fiche détail du place sélectionné
                if (_selectedPlace != null)
                  Positioned(
                    bottom: 0, left: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(
                              _markerIcon(_selectedPlace!.type),
                              color: _markerColor(_selectedPlace!.type),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedPlace!.name,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _selectedPlace = null),
                            ),
                          ]),
                          Text(
                            _selectedPlace!.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => context.push('/place/${_selectedPlace!.id}'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Voir les détails'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ]);
            },
          );
        },
      ),
    );
  }

  // ── Chip filtre par type de place ──
  Widget _filterChip(String label, PlaceType? type) {
    final selected = _filterType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filterType = selected ? null : type),
        selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
        backgroundColor: Colors.white,
      ),
    );
  }

  // ── Chip filtre par ville ──
  Widget _cityChip(String label, String? cityId) {
    final selected = _filterCityId == cityId;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          // ✅ Désélection ou "Toutes les villes" → revenir zoom Maroc
          if (selected || cityId == null) {
            setState(() => _filterCityId = null);
            _mapController.move(const LatLng(31.7917, -7.0926), 5.5);
            return;
          }
          // ✅ Sélection d'une ville → filtrer ET déplacer la carte
          setState(() => _filterCityId = cityId);
          final city = _cities.where((c) => c.id == cityId).firstOrNull;
          if (city != null && _hasValidCoords(city.lat, city.lng)) {
            _mapController.move(LatLng(city.lat, city.lng), 12.5);
          }
        },
        selectedColor: AppTheme.secondaryColor.withValues(alpha: 0.2),
        backgroundColor: Colors.white,
      ),
    );
  }
}