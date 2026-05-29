import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/city.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';
import '../../services/app_texts.dart';

class CitiesScreen extends StatelessWidget {
  const CitiesScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('cities'))),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, citySnap) {
          final cities = citySnap.data ?? <City>[];
          if (cities.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_city, size: 64, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(AppTexts.t('noCitiesYet'), style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text(
                      AppTexts.t('adminAddDataHint'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.push('/admin'),
                      child: Text(AppTexts.t('adminDashboard')),
                    ),
                  ],
                ),
              ),
            );
          }
          return StreamBuilder<List<Place>>(
            stream: DataService.streamPlaces(),
            builder: (ctx, placeSnap) {
              final places = placeSnap.data ?? <Place>[];
              final counts = <String, int>{};
              for (final p in places) {
                counts[p.cityId] = (counts[p.cityId] ?? 0) + 1;
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: cities.length,
                itemBuilder: (ctx, i) {
                  final city = cities[i];
                  final placesCount = counts[city.id] ?? 0;
                  return GestureDetector(
                    onTap: () => context.push('/city/${city.id}'),
                    onLongPress: () => _showTransportModal(ctx, city),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(children: [
                        Expanded(child: CachedNetworkImage(
                          imageUrl: city.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder:(c,u) => const Center(child:CircularProgressIndicator()),
                          errorWidget:(c,u,e) => const Icon(Icons.image, size: 50),
                        )),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Text(city.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text('$placesCount ${AppTexts.t('placesLabel')}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_hasTrain(city))
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: GestureDetector(
                                        onTap: () => _openExternal('https://www.oncf.ma'),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.blue,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.train, size: 14, color: Colors.white),
                                              SizedBox(width: 2),
                                              Text('Train', style: TextStyle(fontSize: 11, color: Colors.white)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: GestureDetector(
                                      onTap: () => _openExternal(_bookingUrlFor(city)),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.hotel, size: 14, color: Colors.white),
                                            SizedBox(width: 2),
                                            Text('Hotel', style: TextStyle(fontSize: 11, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: GestureDetector(
                                      onTap: () => _openExternal(_busUrlFor(city)),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.directions_bus, size: 14, color: Colors.white),
                                            SizedBox(width: 2),
                                            Text('Bus', style: TextStyle(fontSize: 11, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _openExternal(_indriveUrlFor(city)),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.purple,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.local_taxi, size: 14, color: Colors.white),
                                          SizedBox(width: 2),
                                          Text('inDrive', style: TextStyle(fontSize: 11, color: Colors.white)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ]),
                        ),
                      ]),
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

  void _showTransportModal(BuildContext context, City city) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${city.name} - Transport Options',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (_hasTrain(city))
                  ElevatedButton.icon(
                    onPressed: () {
                      _openExternal('https://www.oncf.ma');
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.train),
                    label: const Text('Train ONCF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ElevatedButton.icon(
                  onPressed: () {
                    _openExternal(_bookingUrlFor(city));
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.hotel),
                  label: const Text('Hotels (Booking)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    _openExternal(_busUrlFor(city));
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.directions_bus),
                  label: const Text('Bus'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    _openExternal(_indriveUrlFor(city));
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.local_taxi),
                  label: const Text('inDrive'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}