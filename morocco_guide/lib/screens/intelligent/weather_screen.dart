import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/app_texts.dart';
import '../../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  String? _cityId;
  final Map<String, Future<WeatherData>> _weatherCache = {};

  Future<WeatherData> _weatherFor(City city) {
    return _weatherCache.putIfAbsent(
      city.id,
      () => WeatherService.fetchWeather(city.lat, city.lng),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('weather'))),
      body: StreamBuilder<List<City>>(
        stream: DataService.streamCities(),
        builder: (ctx, snap) {
          final cities = snap.data ?? <City>[];

          var selectedId = _cityId;
          if (selectedId != null && !cities.any((c) => c.id == selectedId)) {
            selectedId = null;
          }
          if (selectedId == null && cities.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              setState(() => _cityId = cities.first.id);
            });
            selectedId = cities.first.id;
          }

          City? city;
          if (selectedId != null) {
            for (final c in cities) {
              if (c.id == selectedId) {
                city = c;
                break;
              }
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Autocomplete<City>(
                  initialValue: city != null
                      ? TextEditingValue(text: city!.name)
                      : TextEditingValue.empty,
                  optionsBuilder: (TextEditingValue textValue) {
                    if (textValue.text.isEmpty) return cities;
                    return cities.where(
                      (c) => c.name.toLowerCase().contains(
                        textValue.text.toLowerCase(),
                      ),
                    );
                  },
                  displayStringForOption: (City c) => c.name,
                  fieldViewBuilder: (ctx, ctrl, focusNode, onSubmitted) {
                    return TextFormField(
                      controller: ctrl,
                      focusNode: focusNode,
                      onFieldSubmitted: (_) => onSubmitted(),
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        labelText: AppTexts.t('weatherCity'),
                        labelStyle: TextStyle(
                          color: AppTheme.primaryColor.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                        floatingLabelStyle: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        suffixIcon: Icon(
                          Icons.arrow_drop_down,
                          color: AppTheme.primaryColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.primaryColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    );
                  },
                  optionsViewBuilder: (ctx, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 3,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (ctx, i) {
                              final c = options.elementAt(i);
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  Icons.location_on_outlined,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                title: Text(
                                  c.name,
                                  style: const TextStyle(fontSize: 15),
                                ),
                                subtitle: Text(
                                  c.region,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                onTap: () => onSelected(c),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  onSelected: (City selected) {
                    setState(() => _cityId = selected.id);
                  },
                ),
                const SizedBox(height: 20),
                if (city == null)
                  Text(
                    AppTexts.t('weatherUnavailable'),
                    style: const TextStyle(color: Colors.grey),
                  )
                else
                  Builder(
                    builder: (ctx) {
                      final currentCity = city!;
                      return FutureBuilder<WeatherData>(
                        future: _weatherFor(currentCity),
                        builder: (ctx, weatherSnap) {
                          if (weatherSnap.hasError) {
                            return Text(
                              '${AppTexts.t('weatherError')}: ${weatherSnap.error}',
                              style: const TextStyle(color: Colors.red),
                            );
                          }
                          if (!weatherSnap.hasData) {
                            return const Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            );
                          }
                          final data = weatherSnap.data!;
                          return Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.08,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  currentCity.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  data.condition,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${data.temperature.toStringAsFixed(1)} °C',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _stat(
                                      AppTexts.t('humidity'),
                                      '${data.humidity}%',
                                    ),
                                    _stat(
                                      AppTexts.t('wind'),
                                      '${data.windSpeed.toStringAsFixed(0)} km/h',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
