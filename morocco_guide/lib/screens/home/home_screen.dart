import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app_theme.dart';
import '../../services/app_texts.dart';
import '../../models/city.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';
import '../../services/api_client.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
            title: Row(children: [
              const Icon(Icons.explore, color: Colors.white),
              const SizedBox(width: 8),
              Text(AppTexts.t('appName'),
                style: const TextStyle(color: Colors.white)),
            ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, citySnap) {
          final cities = citySnap.data ?? <City>[];
          return StreamBuilder<List<Place>>(
            stream: DataService.streamPlaces(),
            builder: (ctx, placeSnap) {
              final places = placeSnap.data ?? <Place>[];
              final counts = <String, int>{};
              for (final p in places) {
                counts[p.cityId] = (counts[p.cityId] ?? 0) + 1;
              }
              final topPlaces = places.toList()
                ..sort((a, b) => b.rating.compareTo(a.rating));
              final displayPlaces = topPlaces.take(5).toList();

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Bannière de bienvenue
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      color: AppTheme.primaryColor.withValues(alpha: 0.5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Bonjour !',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          Text('Où voulez-vous explorer aujourd\'hui ?',
                            style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),

                    // ── Debug: quick API counts (temporary)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: FutureBuilder<Map<String, dynamic>>(
                        future: _fetchApiCounts(),
                        builder: (ctx, snap) {
                          final data = snap.data;
                          if (snap.connectionState == ConnectionState.waiting) {
                            return const Text('DEBUG: Loading...', style: TextStyle(color: Colors.black54, fontSize: 12));
                          }
                          final citiesCount = data?['cities'] ?? 0;
                          final placesCount = data?['places'] ?? 0;
                          final error = data?['error'];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('DEBUG: villes $citiesCount · lieux $placesCount', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                                  TextButton(onPressed: () => setState(() {}), child: const Text('↻', style: TextStyle(fontSize: 16))),
                                ],
                              ),
                              if (error != null) Text('ERROR: $error', style: const TextStyle(color: Colors.red, fontSize: 11)),
                            ],
                          );
                        },
                      ),
                    ),

                    // ── Raccourcis
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(AppTexts.t('shortcuts'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      height: 110,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _actionCard(
                            icon: Icons.search,
                              label: AppTexts.t('search'),
                            color: Colors.deepOrange,
                            onTap: () => context.push('/search'),
                          ),
                          _actionCard(
                            icon: Icons.map,
                              label: AppTexts.t('map'),
                            color: Colors.blue,
                            onTap: () => context.push('/map'),
                          ),
                          _actionCard(
                            icon: Icons.near_me,
                            label: 'Proximite',
                            color: Colors.teal,
                            onTap: () => context.push('/nearby'),
                          ),
                          _actionCard(
                            icon: Icons.wb_sunny,
                              label: AppTexts.t('weather'),
                            color: Colors.amber.shade700,
                            onTap: () => context.push('/weather'),
                          ),
                          _actionCard(
                            icon: Icons.star,
                            label: 'Top lieux',
                            color: Colors.purple,
                            onTap: () => context.push('/recommendations'),
                          ),
                          _actionCard(
                            icon: Icons.camera_alt,
                            label: 'AR',
                            color: Colors.green,
                            onTap: () => context.push('/ar'),
                          ),
                        ],
                      ),
                    ),

                    // ── Section Villes populaires
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(AppTexts.t('popularCities'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      height: 200,
                      child: cities.isEmpty
                          ? const Center(child: Text('Aucune ville'))
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: cities.length,
                              itemBuilder: (ctx, i) {
                                final city = cities[i];
                                final placesCount = counts[city.id] ?? 0;
                                return GestureDetector(
                                  onTap: () => context.push('/city/${city.id}'),
                                  child: Container(
                                    width: 150,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Stack(children: [
                                      CachedNetworkImage(
                                        imageUrl: city.imageUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        placeholder: (ctx, url) =>
                                          const Center(child: CircularProgressIndicator()),
                                        errorWidget: (ctx, url, e) =>
                                          const Icon(Icons.image),
                                      ),
                                      Positioned(
                                        bottom: 0, left: 0, right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          color: Colors.black54,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(city.name,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                              Text('$placesCount lieux',
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ]),
                                  ),
                                );
                              },
                            ),
                    ),

                    // ── Section Lieux à découvrir
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: Text(AppTexts.t('discoverPlaces'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayPlaces.length,
                      itemBuilder: (ctx, i) {
                        final place = displayPlaces[i];
                        return GestureDetector(
                          onTap: () => context.push('/place/${place.id}'),
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomLeft: Radius.circular(12)),
                                child: CachedNetworkImage(
                                  imageUrl: place.imageUrl,
                                  width: 90, height: 90,
                                  fit: BoxFit.cover,
                                  placeholder: (c,u) =>
                                    const Center(child:CircularProgressIndicator()),
                                  errorWidget:(c,u,e) =>
                                    const Icon(Icons.image),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(place.name,
                                    style: const TextStyle(fontWeight:FontWeight.bold),
                                    maxLines: 1, overflow:TextOverflow.ellipsis),
                                  Text(place.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize:12, color:Colors.grey)),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    const Icon(Icons.star,
                                      size:14, color:Colors.amber),
                                    Text(' ${place.rating}',
                                      style: const TextStyle(fontSize:12)),
                                  ]),
                                ],
                              )),
                              const SizedBox(height:8),
                            ]),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          );
        },
      ),
            bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() => _currentIndex = i);
          if (i == 1) context.push('/cities');
          if (i == 2) context.push('/map');
          if (i == 3) context.push('/chatbot');
          if (i == 4) context.push('/profile');
        },
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon:Icon(Icons.home), label:AppTexts.t('home')),
          BottomNavigationBarItem(icon:Icon(Icons.location_city), label:AppTexts.t('cities')),
          BottomNavigationBarItem(icon:Icon(Icons.map), label:AppTexts.t('map')),
          BottomNavigationBarItem(icon:Icon(Icons.chat_bubble), label:AppTexts.t('guide')),
          BottomNavigationBarItem(icon:Icon(Icons.person), label:AppTexts.t('profile')),
        ],
      ),
    );
  }

  Future<Map<String,dynamic>> _fetchApiCounts() async {
    try {
      print('DEBUG: Fetching from ${ApiClient.baseUrl}');
      final citiesJson = await ApiClient.getJson('/cities', auth: false);
      final placesJson = await ApiClient.getJson('/places', auth: false);
      final cities = List.from(citiesJson['cities'] ?? []);
      final places = List.from(placesJson['places'] ?? []);
      print('DEBUG: Got ${cities.length} cities, ${places.length} places');
      return {'cities': cities.length, 'places': places.length, 'error': null};
    } catch (e) {
      print('DEBUG ERROR: $e');
      return {'cities': 0, 'places': 0, 'error': '$e'};
    }
  }

  Widget _actionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}