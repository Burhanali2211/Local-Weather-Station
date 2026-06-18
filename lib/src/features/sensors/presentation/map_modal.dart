import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/sensors/application/sensor_providers.dart';

void showMapModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _MapModal(),
  );
}

class _MapModal extends ConsumerWidget {
  const _MapModal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.glassButton,
            border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Sensor Network Map',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Active Hotspots',
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: devicesAsync.when(
                    data: (devices) {
                      if (devices.isEmpty) {
                        return _buildEmptyState();
                      }
                      return Stack(
                        children: [
                          // Background mock grid
                          Positioned.fill(
                            child: GridPaper(
                              color: Colors.white.withValues(alpha: 0.05),
                              divisions: 2,
                              subdivisions: 1,
                            ),
                          ),
                          // Router node at center
                          Align(
                            alignment: Alignment.center,
                            child: _buildNode('Router', Icons.router, Colors.blueAccent),
                          ),
                          // Device nodes around center
                          ...devices.values.toList().asMap().entries.map((entry) {
                            final index = entry.key;
                            final device = entry.value;
                            // distribute nodes circularly
                            final alignments = [
                              const Alignment(-0.6, -0.6),
                              const Alignment(0.6, -0.6),
                              const Alignment(-0.6, 0.6),
                              const Alignment(0.6, 0.6),
                              const Alignment(0, -0.8),
                              const Alignment(0, 0.8),
                            ];
                            final alignment = alignments[index % alignments.length];
                            
                            return Align(
                              alignment: alignment,
                              child: _buildNode(device.deviceName, Icons.sensors, Colors.greenAccent),
                            );
                          }),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
                    error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.map_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        const Text(
          'No Devices Connected',
          style: TextStyle(color: Colors.white54, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildNode(String name, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.2),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            name,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        )
      ],
    );
  }
}
