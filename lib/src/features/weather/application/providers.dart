import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';

final cityProvider = StateProvider<String>((ref) {
  return 'London';
});

final defaultLocationProvider = FutureProvider.autoDispose<void>((ref) async {
  try {
    final response = await http.get(Uri.parse('http://ip-api.com/json')).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final city = data['city'] as String?;
      if (city != null && city.isNotEmpty) {
        // Update the state provider in the next microtask to avoid modifying during build
        Future.microtask(() {
          ref.read(cityProvider.notifier).state = city;
        });
      }
    }
  } catch (_) {
    // Silently fall back to London if offline or blocked
  }
});

final currentWeatherProvider =
    FutureProvider.autoDispose<WeatherData>((ref) async {
  ref.watch(defaultLocationProvider); // Trigger the location fetch
  final city = ref.watch(cityProvider);
  return ref.watch(weatherRepositoryProvider).getCurrentWeather(city);
});

final hourlyWeatherProvider =
    FutureProvider.autoDispose<ForecastData>((ref) async {
  ref.watch(defaultLocationProvider);
  final city = ref.watch(cityProvider);
  return ref.watch(weatherRepositoryProvider).getHourlyForecast(city);
});
