import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../alerts/alert_model.dart';
import '../application/sensor_providers.dart';

class AlertBanner extends ConsumerStatefulWidget {
  const AlertBanner({super.key, this.deviceId = 'default'});

  final String deviceId;

  @override
  ConsumerState<AlertBanner> createState() => _AlertBannerState();
}

class _AlertBannerState extends ConsumerState<AlertBanner> {
  final Set<String> _dismissedAlerts = {};

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(activeAlertsProvider(widget.deviceId));
    final visibleAlerts = alerts.where((a) => !_dismissedAlerts.contains(a.message)).toList();

    if (visibleAlerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: visibleAlerts.map((alert) => _buildAlertCard(alert)).toList(),
      ),
    );
  }

  Widget _buildAlertCard(SensorAlert alert) {
    final (color, icon) = switch (alert.level) {
      AlertLevel.normal => (Colors.green, Icons.check_circle_outline),
      AlertLevel.warning => (Colors.amber, Icons.warning_amber_rounded),
      AlertLevel.critical => (Colors.red, Icons.error_outline),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${alert.field} Alert',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70, size: 20),
            onPressed: () {
              setState(() {
                _dismissedAlerts.add(alert.message);
              });
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
