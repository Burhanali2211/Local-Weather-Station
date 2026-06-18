import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/sensors/application/sensor_providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:open_weather_example_flutter/src/common_widgets/skeleton.dart';


class CurrentWeather extends ConsumerWidget {
  const CurrentWeather({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityProvider);
    final weatherDataValue = ref.watch(currentWeatherProvider);

    final devicesAsync = ref.watch(devicesProvider);
    final firstDevice = devicesAsync.valueOrNull?.values.firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          firstDevice != null ? firstDevice.deviceName : city,
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 32,
            fontWeight: FontWeight.w500,
            shadows: [Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))],
          ),
        ),
        if (firstDevice != null) ...[
          Text(
            '${firstDevice.sensorData.indoorTemperature.toInt()}°',
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 80,
              fontWeight: FontWeight.w500,
              height: 1.1,
              shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
            ),
          ),
          const Text(
            'INDOOR SENSOR',
            style: TextStyle(
              color: Colors.greenAccent,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          weatherDataValue.when(
            data: (data) => Text(
              'Outdoor: ${data.temp.celsius.toInt()}° (${city})',
              style: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 18,
                fontWeight: FontWeight.w400,
              ),
            ),
            loading: () => const Skeleton(width: 120, height: 20),
            error: (_, __) => const SizedBox(),
          ),
        ] else ...[
          weatherDataValue.when(
            data: (data) => Column(
              children: [
                Text(
                  '${data.temp.celsius.toInt()}°',
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 80,
                    fontWeight: FontWeight.w500,
                    height: 1.1,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                ),
                Text(
                  data.description.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Outdoor Weather',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          loading: () => const Padding(
            padding: EdgeInsets.all(40.0),
            child: Column(
              children: [
                Skeleton(width: 150, height: 80, borderRadius: 16),
                SizedBox(height: 16),
                Skeleton(width: 100, height: 24, borderRadius: 12),
              ],
            ),
          ),
          error: (e, __) => Text(
            e.toString(),
            style: const TextStyle(color: Colors.red),
          ),
        ),
        ],
      ],
    );
  }
}
