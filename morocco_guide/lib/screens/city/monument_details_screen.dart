import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_theme.dart';
import '../../models/place.dart';
import '../../models/city.dart';
import '../../services/app_texts.dart';
import '../../services/data_service.dart';
import '../../services/api_service.dart';

class MonumentDetailsScreen extends StatefulWidget {
  final String placeId;
  const MonumentDetailsScreen({super.key, required this.placeId});

  @override
  State<MonumentDetailsScreen> createState() => _MonumentDetailsState();
}

class _MonumentDetailsState extends State<MonumentDetailsScreen> {
  bool _isFav = false;
  bool _loadingFav = true;
  double _myRating = 4;
  final _commentCtrl = TextEditingController();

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

  bool _hasTrain(City? city) => city != null && _trainCities.contains(city.name);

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

  void _showLoginSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: AppTexts.t('loginToContinue'),
          onPressed: () => context.go('/login'),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _checkFav();
  }

  Future<void> _checkFav() async {
    final fav = await ApiService.isFavorite(widget.placeId);
    if (!mounted) return;
    setState(() {
      _isFav = fav;
      _loadingFav = false;
    });
  }

  Future<void> _toggleFav() async {
    final user = ApiService.currentUser;
    if (user == null) {
      _showLoginSnack(AppTexts.t('loginToFav'));
      return;
    }

    final newFav = !_isFav;
    await ApiService.toggleFavorite(widget.placeId);
    if (!mounted) return;
    setState(() => _isFav = newFav);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newFav ? AppTexts.t('addedToFavorites') : AppTexts.t('removedFromFavorites')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submitReview() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    final user = ApiService.currentUser;
    if (user == null) {
      _showLoginSnack(AppTexts.t('loginToReview'));
      return;
    }
    await ApiService.addReview(widget.placeId, _myRating, _commentCtrl.text.trim());
    _commentCtrl.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avis publié !')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<City>>(
      stream: DataService.streamCities(),
      builder: (ctx, citySnap) {
        final cities = citySnap.data ?? <City>[];
        return StreamBuilder<List<Place>>(
          stream: DataService.streamPlaces(),
          builder: (ctx, snap) {
            final places = snap.data ?? <Place>[];
            final place = places.where((p) => p.id == widget.placeId).toList().isNotEmpty
                ? places.firstWhere((p) => p.id == widget.placeId)
                : null;
            if (place == null) {
              return Scaffold(body: Center(child: Text(AppTexts.t('noPlaceFound'))));
            }
            final city = cities.where((c) => c.id == place.cityId).toList().isNotEmpty
                ? cities.firstWhere((c) => c.id == place.cityId)
                : null;

            return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                actions: [
                  _loadingFav
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : IconButton(
                          icon: Icon(_isFav ? Icons.favorite : Icons.favorite_border, color: Colors.white),
                          onPressed: _toggleFav,
                        ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(place.name, style: const TextStyle(fontSize: 16)),
                  background: CachedNetworkImage(
                    imageUrl: place.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (c, u) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (c, u, e) => const Icon(Icons.image),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber),
                          Text(' ${place.rating}/5', style: const TextStyle(fontSize: 16)),
                          const Spacer(),
                          Chip(
                            label: Text(
                              place.type.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: AppTheme.primaryColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        place.description,
                        style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => context.push('/map?placeId=${place.id}'),
                            icon: const Icon(Icons.map),
                            label: Text(AppTexts.t('viewOnMap')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.push('/ar'),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('AR Scanner'),
                            ),
                          ),
                        ],
                      ),
                      if (city != null) ...[const SizedBox(height: 24),
                      const Text('Transport Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (_hasTrain(city))
                            ElevatedButton.icon(
                              onPressed: () => _openExternal('https://www.oncf.ma'),
                              icon: const Icon(Icons.train),
                              label: const Text('Train ONCF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: () => _openExternal(_bookingUrlFor(city)),
                            icon: const Icon(Icons.hotel),
                            label: const Text('Hotels'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _openExternal(_busUrlFor(city)),
                            icon: const Icon(Icons.directions_bus),
                            label: const Text('Bus'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _openExternal(_indriveUrlFor(city)),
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
                      const SizedBox(height: 28),
                      Text(AppTexts.t('leaveReview'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Text('${AppTexts.t('rating')} : '),
                          DropdownButton<double>(
                            value: _myRating,
                            items: [1, 2, 3, 4, 5]
                                .map(
                                  (n) => DropdownMenuItem(
                                    value: n.toDouble(),
                                    child: Text('$n ⭐'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _myRating = v ?? 4),
                          ),
                        ],
                      ),
                      TextField(
                        controller: _commentCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _submitReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(AppTexts.t('publishReview')),
                      ),
                      const SizedBox(height: 24),
                      Text(AppTexts.t('visitorReviews'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      StreamBuilder<List<Map<String, dynamic>>>(
                        stream: ApiService.streamReviews(widget.placeId),
                        builder: (ctx, snap) {
                          if (snap.hasError) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${AppTexts.t('reviewsUnavailableWithError')}: ${snap.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            );
                          }
                          if (!snap.hasData) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          final reviews = snap.data!;
                          if (reviews.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Aucun avis pour l\'instant.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            );
                          }
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: reviews.length,
                            itemBuilder: (c, i) {
                              final d = reviews[i];
                              return Card(
                                margin: const EdgeInsets.only(top: 8),
                                child: ListTile(
                                  title: Text((d['userName'] ?? '').toString()),
                                  subtitle: Text((d['comment'] ?? '').toString()),
                                  trailing: Text('${d['rating']} ⭐'),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
          },
        );
      },
    );
  }
}
