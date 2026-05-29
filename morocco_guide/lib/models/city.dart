class City {
  final String id, name, description, imageUrl, region;
  final double lat, lng;
  final int placesCount;

  const City({
    required this.id, required this.name,
    required this.description, required this.imageUrl,
    required this.region, required this.lat,
    required this.lng, this.placesCount = 0,
  });

  factory City.fromMap(String id, Map<String, dynamic> data) {
    double _parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }
    return City(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      region: data['region'] ?? '',
      lat: _parseDouble(data['lat']),
      lng: _parseDouble(data['lng']),
      placesCount: (data['placesCount'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'region': region,
      'lat': lat,
      'lng': lng,
      'placesCount': placesCount,
    };
  }

  City copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? region,
    double? lat,
    double? lng,
    int? placesCount,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      region: region ?? this.region,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      placesCount: placesCount ?? this.placesCount,
    );
  }
}