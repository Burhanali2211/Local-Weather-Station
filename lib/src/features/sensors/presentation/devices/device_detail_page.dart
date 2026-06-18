import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sensor_providers.dart';
import '../alert_banner.dart';
import '../charts/sparkline_dashboard.dart';
import '../sensor_dashboard.dart';
import '../trend_summary_card.dart';

class DeviceDetailPage extends ConsumerWidget {
  const DeviceDetailPage({super.key, required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);
    final device = devicesAsync.valueOrNull?[deviceId];

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        title: Text(device?.deviceName ?? 'Device Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AlertBanner(deviceId: deviceId),
              const SizedBox(height: 16),
              SensorDashboard(deviceId: deviceId),
              const SizedBox(height: 24),
              SparklineDashboard(deviceId: deviceId),
              const SizedBox(height: 24),
              TrendSummaryCard(deviceId: deviceId),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
