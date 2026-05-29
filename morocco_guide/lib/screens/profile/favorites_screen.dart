import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/app_texts.dart';
import '../../models/place.dart';
import '../../services/api_service.dart';
import '../../services/data_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<String> _favIds = [];
  bool _loading = true;
  bool _needsLogin = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = ApiService.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _needsLogin = true;
        _loading = false;
        _favIds = [];
      });
      return;
    }
    final ids = await ApiService.getFavorites();
    if (!mounted) return;
    setState(() {
      _needsLogin = false;
      _loading = false;
      _favIds = ids;
    });
  }

  Future<void> _removeFavorite(String id) async {
    await ApiService.toggleFavorite(id);
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('favorites'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _needsLogin
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(AppTexts.t('loginToContinue'),
                          style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.go('/login'),
                        child: Text(AppTexts.t('login')),
                      ),
                    ],
                  ),
                )
              : StreamBuilder<List<Place>>(
                  stream: DataService.streamPlaces(),
                  builder: (ctx, snap) {
                    final places = snap.data ?? <Place>[];
                    final favPlaces = places.where((p) => _favIds.contains(p.id)).toList();
                    if (favPlaces.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(AppTexts.t('noDataYet'), style: const TextStyle(color: Colors.grey)),
                            Text(AppTexts.t('loginToFav'), style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: favPlaces.length,
                      itemBuilder: (ctx, i) {
                        final p = favPlaces[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            onTap: () => context.push('/place/${p.id}'),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: p.imageUrl, width: 56, height: 56, fit: BoxFit.cover,
                                placeholder: (c, u) => const CircularProgressIndicator(),
                                errorWidget: (c, u, e) => const Icon(Icons.image),
                              ),
                            ),
                            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Row(children: [
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                              Text(' ${p.rating}'),
                            ]),
                            trailing: IconButton(
                              icon: const Icon(Icons.favorite, color: Colors.red),
                              onPressed: () => _removeFavorite(p.id),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}