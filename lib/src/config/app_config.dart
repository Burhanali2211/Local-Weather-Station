import 'package:flutter_riverpod/flutter_riverpod.dart';

enum WeatherSource {
  openWeather,
  fastApi,
}

class AppConfig {
  const AppConfig({
    required this.weatherSource,
    required this.fastApiBaseUrl,
  });

  final WeatherSource weatherSource;
  final String fastApiBaseUrl;
}

final appConfigProvider = Provider<AppConfig>((ref) {
  return const AppConfig(
    weatherSource: WeatherSource.fastApi,
    fastApiBaseUrl: 'http://127.0.0.1:8000',
  );
});
