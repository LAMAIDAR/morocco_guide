import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  static Future<WeatherData> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code&timezone=auto',
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Weather API error ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw Exception('Weather data unavailable');
    }
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;
    return WeatherData(
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      condition: _labelFor(code),
    );
  }

  static String _labelFor(int code) {
    switch (code) {
      case 0:
        return 'Ciel dégagé';
      case 1:
      case 2:
      case 3:
        return 'Partiellement nuageux';
      case 45:
      case 48:
        return 'Brouillard';
      case 51:
      case 53:
      case 55:
        return 'Bruine';
      case 61:
      case 63:
      case 65:
        return 'Pluie';
      case 71:
      case 73:
      case 75:
        return 'Neige';
      case 80:
      case 81:
      case 82:
        return 'Averses';
      case 95:
        return 'Orage';
      default:
        return 'Conditions variées';
    }
  }
}

class WeatherData {
  final double temperature;
  final int humidity;
  final double windSpeed;
  final String condition;

  const WeatherData({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
  });
}
