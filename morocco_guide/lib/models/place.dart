enum PlaceType {
  monument,
  restaurant,
  hotel,
  cafe,
  activite,
  mall,
  salon,
  guichet,
  gym,
  terrain,
  musee,
  bar,
  disco,
  mosquee,
  hopital,
  pharmacie,
  police,
}

class Place {
  final String id, name, description, imageUrl, cityId;
  final double lat, lng;
  final PlaceType type;
  final double rating;

  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.cityId,
    required this.lat,
    required this.lng,
    required this.type,
    this.rating = 4.0,
  });

  factory Place.fromMap(String id, Map<String, dynamic> data) {
    double _parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }

    return Place(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      cityId: data['cityId'] ?? '',
      lat: _parseDouble(data['lat']),
      lng: _parseDouble(data['lng']),
      type: placeTypeFromString(data['type'] ?? 'monument'),
      rating: _parseDouble(data['rating'] ?? 4.0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'cityId': cityId,
      'lat': lat,
      'lng': lng,
      'type': type.name,
      'rating': rating,
    };
  }

  Place copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? cityId,
    double? lat,
    double? lng,
    PlaceType? type,
    double? rating,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      cityId: cityId ?? this.cityId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      type: type ?? this.type,
      rating: rating ?? this.rating,
    );
  }
}

PlaceType placeTypeFromString(String value) {
  switch (value.toLowerCase()) {
    case 'restaurant': return PlaceType.restaurant;
    case 'hotel':      return PlaceType.hotel;
    case 'cafe':       return PlaceType.cafe;
    case 'activite':   return PlaceType.activite;
    case 'mall':       return PlaceType.mall;
    case 'salon':      return PlaceType.salon;
    case 'guichet':    return PlaceType.guichet;
    case 'gym':        return PlaceType.gym;
    case 'terrain':    return PlaceType.terrain;
    case 'musee':      return PlaceType.musee;
    case 'bar':        return PlaceType.bar;
    case 'disco':      return PlaceType.disco;
    case 'mosquee':    return PlaceType.mosquee;
    case 'hopital':    return PlaceType.hopital;
    case 'pharmacie':  return PlaceType.pharmacie;
    case 'police':     return PlaceType.police;
    case 'monument':
    default:           return PlaceType.monument;
  }
}
