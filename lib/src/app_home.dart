import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/sensors/history/sensor_history_providers.dart';
import 'package:open_weather_example_flutter/src/features/sensors/presentation/devices/device_dashboard.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/current_weather.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/daily_forecast_card.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/hourly_weather.dart';
import 'package:open_weather_example_flutter/src/features/settings/presentation/settings_screen.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/city_search_modal.dart';
import 'package:open_weather_example_flutter/src/features/sensors/presentation/map_modal.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'dart:ui';

class AppHome extends ConsumerStatefulWidget {
  const AppHome({super.key});

  @override
  ConsumerState<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends ConsumerState<AppHome> {
  bool _showSensors = false;

  @override
  Widget build(BuildContext context) {
    // Keep the auto-save provider alive so WebSocket readings are recorded
    ref.watch(sensorAutoSaveProvider);
    
    final weatherDataValue = ref.watch(currentWeatherProvider);
    
    List<Color> bgColors = AppColors.darkModeGradient;
    
    weatherDataValue.whenData((data) {
      final isDay = data.icon.endsWith('d');
      final main = data.description.toLowerCase();
      
      if (main.contains('clear')) {
        bgColors = isDay 
            ? [const Color(0xFF4FA2FE), const Color(0xFF73CAFD)] // iOS-like bright sunny
            : [const Color(0xFF0A183D), const Color(0xFF163A76)]; // Deep clear night
      } else if (main.contains('cloud')) {
        bgColors = isDay 
            ? [const Color(0xFF758C9F), const Color(0xFFA8B9C8)] // Soft cloudy day
            : [const Color(0xFF233040), const Color(0xFF384B5F)]; // Cloudy night
      } else if (main.contains('rain') || main.contains('drizzle')) {
        bgColors = isDay 
            ? [const Color(0xFF506886), const Color(0xFF7D94AD)] // Rainy day
            : [const Color(0xFF1A2639), const Color(0xFF2C405A)]; // Rainy night
      } else if (main.contains('snow')) {
        bgColors = isDay 
            ? [const Color(0xFFA2BBE6), const Color(0xFFD1E1F9)] // Crisp snowy day
            : [const Color(0xFF2A3F61), const Color(0xFF44628B)]; // Snowy night
      } else if (main.contains('thunderstorm')) {
        bgColors = [const Color(0xFF262B3D), const Color(0xFF414A6B)]; // Thunderstorm
      } else if (main.contains('mist') || main.contains('fog') || main.contains('haze')) {
        bgColors = isDay 
            ? [const Color(0xFFA0AAB2), const Color(0xFFC2CCD4)] // Misty day
            : [const Color(0xFF28323C), const Color(0xFF425160)]; // Misty night
      }
    });

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeInOut,
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: bgColors,
          ),
        ),
        child: Stack(
          children: [
            // Main Content
            SafeArea(
              child: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _showSensors
                        ? const _SensorsTab()
                        : const _WeatherHomeTab(),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white, size: 28),
                      onPressed: () {
                        showAddDeviceModal(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // Full-width Attached Glass Bottom Navigation Bar with Rounded Tops
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.5),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildNavIcon(
                              icon: Icons.home_rounded,
                              label: 'Home',
                              isSelected: !_showSensors,
                              onTap: () => setState(() => _showSensors = false),
                            ),
                            _buildNavIcon(
                              icon: Icons.grid_view_rounded,
                              label: 'Sensors',
                              isSelected: _showSensors,
                              onTap: () => setState(() => _showSensors = true),
                            ),
                            _buildNavIcon(
                              icon: Icons.map_rounded,
                              label: 'Map',
                              isSelected: false,
                              onTap: () => showMapModal(context),
                            ),
                            _buildNavIcon(
                              icon: Icons.search_rounded,
                              label: 'Search',
                              isSelected: false,
                              onTap: () => showCitySearchModal(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isSelected 
              ? Border.all(color: Colors.white.withValues(alpha: 0.2), width: 0.5) 
              : Border.all(color: Colors.transparent, width: 0.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white60,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherHomeTab extends StatelessWidget {
  const _WeatherHomeTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 48), // Spacing from top
          const CurrentWeather(),
          const SizedBox(height: 32),
          const HourlyWeather(),
          const SizedBox(height: 16),
          const DailyForecastCard(),
          const SizedBox(height: 48),
          Center(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/logo.png', height: 48, width: 48),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Developed and created by Pi Jam Foundation',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 100), // Space for floating buttons
        ],
      ),
    );
  }
}

class _SensorsTab extends StatelessWidget {
  const _SensorsTab();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 16.0),
            child: DeviceDashboard(),
          ),
          SizedBox(height: 100),
        ],
      ),
    );
  }
}
