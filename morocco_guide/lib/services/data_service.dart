import '../models/city.dart';
import '../models/place.dart';
import 'dart:async';
import 'api_client.dart';
import 'api_service.dart';
import 'mock_data.dart';

class DataService {
  static List<City> _cachedCities = const <City>[];
  static List<Place> _cachedPlaces = const <Place>[];

  static Stream<List<City>> streamCities() {
    _citiesController ??= StreamController<List<City>>.broadcast(onListen: () async {
      final list = await _fetchCities();
      // ignore: avoid_print
      print('DataService: initial cities load count=${list.length}');
      if (!_citiesController!.isClosed) _citiesController!.add(list);
    });

    _ensureCitiesTimerRunning();

    return _citiesController!.stream.startWith(_cachedCities);
  }

  static Stream<List<Place>> streamPlaces() {
    // Use a broadcast controller so we can push updates immediately after upserts
    _placesController ??= StreamController<List<Place>>.broadcast(onListen: () async {
      // initial load
      final list = await _fetchPlaces();
      // ignore: avoid_print
      print('DataService: initial places load count=${list.length}');
      if (!_placesController!.isClosed) _placesController!.add(list);
    });

    // start periodic refresh if not already running
    _ensurePlacesTimerRunning();

    return _placesController!.stream.startWith(_cachedPlaces);
  }

  static StreamController<List<City>>? _citiesController;
  static StreamController<List<Place>>? _placesController;
  static Timer? _citiesTimer;
  static Timer? _placesTimer;

  static void _ensureCitiesTimerRunning() {
    if (_citiesTimer != null && _citiesTimer!.isActive) return;
    _citiesTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final list = await _fetchCities();
      // ignore: avoid_print
      print('DataService: periodic cities refresh count=${list.length}');
      if (_citiesController != null && !_citiesController!.isClosed) {
        _citiesController!.add(list);
      }
    });
  }

  static Future<List<City>> _fetchCities() async {
    // ignore: avoid_print
    print('DataService: streamCities isReady=${ApiService.isReady} base=${ApiClient.baseUrl} token=${ApiClient.token}');
    if (!ApiService.isReady) return const <City>[];
    try {
      final json = await ApiClient.getJson('/cities');
      // ignore: avoid_print
      print('DataService: streamCities fetched json keys=${json.keys}');
      final cities = List<Map<String, dynamic>>.from((json['cities'] as List? ?? const []).map((e) => (e as Map).cast<String, dynamic>()));
      final mapped = cities.map((m) => City.fromMap(m['id'].toString(), m)).toList();
      _cachedCities = mapped;
      // ignore: avoid_print
      print('DataService: streamCities mapped count=${mapped.length}');
      return mapped;
    } catch (e, st) {
      // ignore: avoid_print
      print('DataService: fetchCities error -> $e');
      // ignore: avoid_print
      print(st);
      return const <City>[];
    }
  }

  static void _ensurePlacesTimerRunning() {
    if (_placesTimer != null && _placesTimer!.isActive) return;
    _placesTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final list = await _fetchPlaces();
      // ignore: avoid_print
      print('DataService: periodic places refresh count=${list.length}');
      if (_placesController != null && !_placesController!.isClosed) {
        _placesController!.add(list);
      }
    });
  }

  static Future<List<Place>> _fetchPlaces() async {
    if (!ApiService.isReady) return const <Place>[];
    try {
      final json = await ApiClient.getJson('/places');
      // ignore: avoid_print
      print('DataService: fetchPlaces fetched json keys=${json.keys}');
      final places = List<Map<String, dynamic>>.from((json['places'] as List? ?? const []).map((e) => (e as Map).cast<String, dynamic>()));
      final mapped = places.map((m) => Place.fromMap(m['id'].toString(), m)).toList();
      _cachedPlaces = mapped;
      // ignore: avoid_print
      print('DataService: fetchPlaces mapped count=${mapped.length}');
      return mapped;
    } catch (e, st) {
      // Debug logging for places fetch failures
      // ignore: avoid_print
      print('DataService: fetchPlaces error -> $e');
      // ignore: avoid_print
      print(st);
      return const <Place>[];
    }
  }

  static Future<void> upsertCity(City city, {bool isNew = false}) async {
    if (!ApiService.isReady) return;
    if (isNew || city.id.trim().isEmpty) {
      await ApiClient.postJson('/admin/cities', body: city.toMap());
    } else {
      await ApiClient.patchJson('/admin/cities/${city.id}', body: city.toMap());
    }
  }

  static Future<void> deleteCity(String id) async {
    if (!ApiService.isReady) return;
    await ApiClient.deleteJson('/admin/cities/$id');
  }

  static Future<void> upsertPlace(Place place, {bool isNew = false}) async {
    if (!ApiService.isReady) return;
    if (isNew || place.id.trim().isEmpty) {
      await ApiClient.postJson('/admin/places', body: place.toMap());
      // refresh places stream so UI sees the new place immediately
      final list = await _fetchPlaces();
      if (_placesController != null && !_placesController!.isClosed) _placesController!.add(list);
    } else {
      await ApiClient.patchJson('/admin/places/${place.id}', body: place.toMap());
      final list = await _fetchPlaces();
      if (_placesController != null && !_placesController!.isClosed) _placesController!.add(list);
    }
  }

  static Future<void> deletePlace(String id) async {
    if (!ApiService.isReady) return;
    await ApiClient.deleteJson('/admin/places/$id');
  }

  static Future<bool> seedMockData({bool overwrite = false}) async {
    if (!ApiService.isReady) return false;
    if (!overwrite) {
      try {
        final json = await ApiClient.getJson('/cities');
        final cities = List<Map<String, dynamic>>.from((json['cities'] as List? ?? const []));
        if (cities.isNotEmpty) return false;
      } catch (_) {}
    }

    for (final city in MockData.cities) {
      await ApiClient.postJson('/admin/cities', body: {
        'name': city.name,
        'description': city.description,
        'imageUrl': city.imageUrl,
        'region': city.region,
        'lat': city.lat,
        'lng': city.lng,
      });
    }

    for (final place in MockData.places) {
      await ApiClient.postJson('/admin/places', body: {
        'cityId': place.cityId,
        'name': place.name,
        'description': place.description,
        'imageUrl': place.imageUrl,
        'lat': place.lat,
        'lng': place.lng,
        'type': place.type.name,
        'rating': place.rating,
      });
    }

    return true;
  }

  static String makeId(String name) {
    final cleaned = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return cleaned.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : cleaned;
  }
}

extension _StreamStartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
