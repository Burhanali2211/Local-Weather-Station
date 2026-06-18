import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:open_weather_example_flutter/src/common_widgets/skeleton.dart';
import 'dart:ui';

class HourlyWeather extends ConsumerWidget {
  const HourlyWeather({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastDataValue = ref.watch(hourlyWeatherProvider);

    return forecastDataValue.when(
      data: (forecastData) {
        // limit to next 24 hours
        final items = [
          forecastData.list[0],
          forecastData.list[1],
          forecastData.list[2],
          forecastData.list[3],
          forecastData.list[4],
        ];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.glassCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.glassDivider),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: items.map((data) => _HourlyItem(data: data)).toList(),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.glassCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassDivider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (index) {
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Skeleton(width: 40, height: 16, borderRadius: 8),
                      SizedBox(height: 8),
                      Skeleton(width: 40, height: 40, borderRadius: 20),
                      SizedBox(height: 8),
                      Skeleton(width: 32, height: 18, borderRadius: 8),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
      error: (e, __) => Text(e.toString()),
    );
  }
}

class _HourlyItem extends StatelessWidget {
  const _HourlyItem({required this.data});
  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final temp = data.temp.celsius.toInt().toString();
    // Check if it's the very first item to label it 'Now' instead of the time
    final timeStr = DateFormat('HH:mm').format(data.date);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeStr,
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        WeatherIconImage(iconUrl: data.iconUrl, size: 40),
        const SizedBox(height: 8),
        Text(
          '$temp°',
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
