import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/domain/weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:open_weather_example_flutter/src/common_widgets/skeleton.dart';
import 'dart:ui';

class DailyForecastCard extends ConsumerWidget {
  const DailyForecastCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastDataValue = ref.watch(hourlyWeatherProvider);

    return forecastDataValue.when(
      data: (forecastData) {
        // Mock daily aggregations by taking 1 sample per day (every 8th item)
        final dailyItems = [
          for (int i = 0; i < forecastData.list.length; i += 8) forecastData.list[i]
        ];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.glassCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.glassDivider),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: AppColors.textGrey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Daily Forecast',
                          style: TextStyle(
                            color: AppColors.textGrey.withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: AppColors.glassDivider, height: 1),
                    ...dailyItems.asMap().entries.map((entry) {
                      final isLast = entry.key == dailyItems.length - 1;
                      return Column(
                        children: [
                          _buildDailyRow(entry.value, isFirst: entry.key == 0),
                          if (!isLast) const Divider(color: AppColors.glassDivider, height: 1),
                        ],
                      );
                    }),
                  ],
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.glassCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassDivider),
              ),
              child: Column(
                children: List.generate(5, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Skeleton(width: 80, height: 20, borderRadius: 8),
                        Skeleton(width: 32, height: 32, borderRadius: 16),
                        Skeleton(width: 60, height: 20, borderRadius: 8),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
      error: (e, __) => Center(child: Text(e.toString())),
    );
  }

  Widget _buildDailyRow(WeatherData data, {required bool isFirst}) {
    final dayName = isFirst ? 'Today' : DateFormat.EEEE().format(data.date);
    final maxTemp = data.maxTemp.celsius.toInt().toString();
    final minTemp = data.minTemp.celsius.toInt().toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              dayName,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: WeatherIconImage(iconUrl: data.iconUrl, size: 32),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$minTemp°',
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  ' / ',
                  style: TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '$maxTemp°',
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
