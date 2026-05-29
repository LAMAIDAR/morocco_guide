import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';
import '../../models/city.dart';

class NearbyPlacesScreen extends StatefulWidget {
  const NearbyPlacesScreen({super.key});

  @override
  State<NearbyPlacesScreen> createState() => _NearbyPlacesScreenState();
}

class _NearbyPlacesScreenState extends State<NearbyPlacesScreen> {
  bool _loading = true;
  String? _error;
  LatLng _userPos = const LatLng(AppConstants.defaultLat, AppConstants.defaultLng);

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() {
          _error = 'Localisation desactivee';
          _loading = false;
        });
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        setState(() {
          _error = 'Permission localisation refusee';
          _loading = false;
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _userPos = LatLng(pos.latitude, pos.longitude);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Impossible de recuperer la position';
        _loading = false;
      });
    }
  }

  List<_PlaceDistance> _buildList(List<Place> places) {
    const dist = Distance();
    final items = places.map((p) {
      final meters = dist(_userPos, LatLng(p.lat, p.lng));
      return _PlaceDistance(place: p, meters: meters);
    }).toList();
    items.sort((a, b) => a.meters.compareTo(b.meters));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lieux à proximité')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_off, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                            onPressed: _loadLocation,
                            child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : StreamBuilder<List<City>>(
                  stream: DataService.streamCities(),
                  builder: (ctx, citySnap) {
                    final cities = citySnap.data ?? <City>[];
                    return StreamBuilder<List<Place>>(
                      stream: DataService.streamPlaces(),
                      builder: (ctx, placeSnap) {
                        final places = placeSnap.data ?? <Place>[];
                        final items = _buildList(places);
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (ctx, i) {
                            final item = items[i];
                            final km = (item.meters / 1000).toStringAsFixed(1);
                            final match = cities.where((c) => c.id == item.place.cityId).toList();
                            final city = match.isNotEmpty ? match.first.name : item.place.cityId;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                onTap: () => context.push('/place/${item.place.id}'),
                                leading: const Icon(Icons.place),
                                title: Text(item.place.name),
                                subtitle: Text('$city · ${item.place.type.name}'),
                                trailing: Text('$km km'),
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

class _PlaceDistance {
  final Place place;
  final double meters;
  const _PlaceDistance({required this.place, required this.meters});
}
