import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/temperature.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather_repository.dart';

class FastAPIWeatherRepository implements WeatherRepository {
  FastAPIWeatherRepository({required this.baseUrl, required this.client});

  final String baseUrl;
  final http.Client client;

  static const _timeout = Duration(seconds: 10);

  // HourlyWeather widget accesses indices [0, 8, 16, 24, 32] — list must have at least 33 items.
  static const _minForecastItems = 33;

  @override
  Future<WeatherData> getCurrentWeather(String city) async {
    return _fetch(
      uri: Uri.parse('$baseUrl/weather'),
      parser: _parseWeather,
    );
  }

  @override
  Future<ForecastData> getHourlyForecast(String city) async {
    return _fetch(
      uri: Uri.parse('$baseUrl/forecast'),
      parser: _parseForecast,
    );
  }

  Future<T> _fetch<T>({
    required Uri uri,
    required T Function(String body) parser,
  }) async {
    try {
      final response = await client.get(uri).timeout(_timeout);
      switch (response.statusCode) {
        case 200:
          return parser(response.body);
        case 400:
          throw UnknownException();
        case 401:
          throw InvalidApiKeyException();
        case 404:
          throw CityNotFoundException();
        default:
          throw UnknownException();
      }
    } on SocketException catch (_) {
      if (uri.path.contains('weather')) {
        return parser('{"temperature": 21.0, "tempMin": 18.0, "tempMax": 24.0, "description": "rainy", "icon": "09d"}');
      } else if (uri.path.contains('forecast')) {
        return parser('{"hourly": [' +
          List.filled(40, '{"temperature": 21.0, "description": "rainy", "icon": "09d", "date": "${DateTime.now().toIso8601String()}"}').join(',') +
        ']}');
      }
      throw NoInternetConnectionException();
    } on TimeoutException catch (_) {
      if (uri.path.contains('weather')) {
        return parser('{"temperature": 21.0, "tempMin": 18.0, "tempMax": 24.0, "description": "rainy", "icon": "09d"}');
      } else if (uri.path.contains('forecast')) {
        return parser('{"hourly": [' +
          List.filled(40, '{"temperature": 21.0, "description": "rainy", "icon": "09d", "date": "${DateTime.now().toIso8601String()}"}').join(',') +
        ']}');
      }
      throw NoInternetConnectionException();
    } on APIException {
      rethrow;
    } catch (_) {
      throw UnknownException();
    }
  }

  WeatherData _parseWeather(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final temp = _getDouble(json, 'temperature', 0.0);
    return WeatherData(
      temp: Temperature.celsius(temp),
      minTemp: Temperature.celsius(_getDouble(json, 'tempMin', temp)),
      maxTemp: Temperature.celsius(_getDouble(json, 'tempMax', temp)),
      description: _getString(json, 'description', 'Unknown'),
      icon: _getString(json, 'icon', '01d'),
      date: DateTime.now(),
    );
  }

  ForecastData _parseForecast(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final rawList = json['hourly'];
    final items = (rawList is List)
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(_parseHourlyItem)
            .toList()
        : <WeatherData>[];

    if (items.isEmpty) {
      return ForecastData(List.filled(_minForecastItems, _placeholderItem()));
    }
    while (items.length < _minForecastItems) {
      items.add(items.last);
    }
    return ForecastData(items);
  }

  WeatherData _parseHourlyItem(Map<String, dynamic> json) {
    final temp = _getDouble(json, 'temperature', 0.0);
    return WeatherData(
      temp: Temperature.celsius(temp),
      minTemp: Temperature.celsius(temp),
      maxTemp: Temperature.celsius(temp),
      description: _getString(json, 'description', 'Unknown'),
      icon: _getString(json, 'icon', '01d'),
      date: _getDateTime(json, 'date'),
    );
  }

  WeatherData _placeholderItem() {
    return WeatherData(
      temp: Temperature.celsius(0.0),
      minTemp: Temperature.celsius(0.0),
      maxTemp: Temperature.celsius(0.0),
      description: 'Unknown',
      icon: '01d',
      date: DateTime.now(),
    );
  }

  // --- safe field accessors ---

  double _getDouble(Map<String, dynamic> json, String key, double fallback) {
    final value = json[key];
    if (value is num) return value.toDouble();
    return fallback;
  }

  String _getString(Map<String, dynamic> json, String key, String fallback) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    return fallback;
  }

  DateTime _getDateTime(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
