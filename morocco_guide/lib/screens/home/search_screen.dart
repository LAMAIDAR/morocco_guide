import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/place.dart';
import '../../core/app_theme.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/app_texts.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  PlaceType? _type;

  List<Place> _results(List<Place> places, List<City> cities) {
    var list = places.toList();
    if (_type != null) list = list.where((p) => p.type == _type).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      final cityNames = {
        for (final c in cities) c.id: c.name.toLowerCase(),
      };
      list = list.where((p) {
        final cityName = cityNames[p.cityId] ?? '';
        return p.name.toLowerCase().contains(q) ||
            p.cityId.toLowerCase().contains(q) ||
            cityName.contains(q);
      }).toList();
    }
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:Text(AppTexts.t('search'))),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, citySnap) {
          final cities = citySnap.data ?? <City>[];
          return StreamBuilder<List<Place>>(
            stream: DataService.streamPlaces(),
            builder: (ctx, placeSnap) {
              final places = placeSnap.data ?? <Place>[];
              final results = _results(places, cities);
              return Column(children: [
                Padding(
                  padding:const EdgeInsets.all(12),
                  child: TextField(
                    controller:_ctrl, autofocus:true,
                    onChanged:(v) => setState(()=>_query=v),
                    decoration: InputDecoration(
                      hintText:'Koutoubia, Marrakech, restaurant...',
                      prefixIcon:const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty ? IconButton(icon:const Icon(Icons.clear),onPressed:(){_ctrl.clear();setState(()=>_query='');}) : null,
                      border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    _chip('Tous', null),
                    _chip('Monuments', PlaceType.monument),
                    _chip('Restaurants', PlaceType.restaurant),
                    _chip('Hôtels', PlaceType.hotel),
                    _chip('Cafés', PlaceType.cafe),
                    _chip('Activités', PlaceType.activite),
                    // Nouveaux :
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
                const SizedBox(height:8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${results.length} résultats',
                      style: const TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(height:8),
                Expanded(
                  child: results.isEmpty
                    ? const Center(child:Text('Aucun résultat trouvé',style:TextStyle(color:Colors.grey)))
                    : ListView.builder(
                        padding:const EdgeInsets.symmetric(horizontal:12),
                        itemCount:results.length,
                        itemBuilder:(ctx,i) {
                          final p = results[i];
                          final cityName = cities.where((c) => c.id == p.cityId).toList().isNotEmpty
                              ? cities.firstWhere((c) => c.id == p.cityId).name
                              : p.cityId;
                          return Card(
                            margin:const EdgeInsets.only(bottom:10),
                            shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),
                            child:ListTile(
                              onTap:()=>context.push('/place/${p.id}'),
                              leading:ClipRRect(borderRadius:BorderRadius.circular(8),child:CachedNetworkImage(imageUrl:p.imageUrl,width:56,height:56,fit:BoxFit.cover,placeholder:(c,u)=>const CircularProgressIndicator(),errorWidget:(c,u,e)=>const Icon(Icons.image))),
                              title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold)),
                              subtitle:Text('$cityName · ${p.type.name}'),
                              trailing:Row(mainAxisSize:MainAxisSize.min,children:[
                                IconButton(
                                  icon: const Icon(Icons.map),
                                  onPressed: () => context.push('/map?placeId=${p.id}'),
                                ),
                                const Icon(Icons.star,size:14,color:Colors.amber),
                                Text('${p.rating}'),
                              ]),
                            ),
                          );
                        },
                      ),
                ),
              ]);
            },
          );
        },
      ),
    );
  }

  Widget _chip(String label, PlaceType? type) {
    final sel = _type == type;
    return Padding(padding:const EdgeInsets.only(right:6),child:FilterChip(label:Text(label),selected:sel,onSelected:(_)=>setState(()=>_type=sel?null:type),selectedColor:AppTheme.primaryColor.withValues(alpha: 0.2)));
  }
}
