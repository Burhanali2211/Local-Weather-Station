import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/config/app_config.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/fastapi_weather_repository.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather_repository.dart';

class OpenWeatherRepository implements WeatherRepository {
  OpenWeatherRepository({required this.api, required this.client});
  final OpenWeatherMapAPI api;
  final http.Client client;

  @override
  Future<WeatherData> getCurrentWeather(String city) async {
    final weather = await _getData(
      uri: api.weather(city),
      builder: (data) => Weather.fromJson(data),
    );
    return WeatherData.from(weather);
  }

  @override
  Future<ForecastData> getHourlyForecast(String city) async {
    final forecast = await _getData(
      uri: api.forecast(city),
      builder: (data) => Forecast.fromJson(data),
    );
    return ForecastData.from(forecast);
  }

  Future<T> _getData<T>({
    required Uri uri,
    required T Function(dynamic data) builder,
  }) async {
    try {
      final response = await client.get(uri);
      switch (response.statusCode) {
        case 200:
          final data = json.decode(response.body);
          return builder(data);
        case 401:
          throw InvalidApiKeyException();
        case 404:
          throw CityNotFoundException();
        default:
          throw UnknownException();
      }
    } on SocketException catch (_) {
      throw NoInternetConnectionException();
    }
  }
}

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  final client = http.Client();

  if (config.weatherSource == WeatherSource.fastApi) {
    return FastAPIWeatherRepository(
      baseUrl: config.fastApiBaseUrl,
      client: client,
    );
  }

  const apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: APIKeys.openWeatherAPIKey,
  );
  return OpenWeatherRepository(
    api: OpenWeatherMapAPI(apiKey),
    client: client,
  );
});
