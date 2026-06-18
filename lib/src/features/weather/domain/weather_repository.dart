import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';

abstract class WeatherRepository {
  Future<WeatherData> getCurrentWeather(String city);
  Future<ForecastData> getHourlyForecast(String city);
}
