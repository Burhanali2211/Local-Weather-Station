import 'package:flutter/material.dart';
import '../application/connection_quality_service.dart';

class ConnectionStatusChip extends StatelessWidget {
  const ConnectionStatusChip({super.key, required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      ConnectionStatus.connected => ('Live', Colors.greenAccent),
      ConnectionStatus.connecting => ('Connecting', Colors.orangeAccent),
      ConnectionStatus.reconnecting => ('Reconnecting', Colors.orangeAccent),
      ConnectionStatus.poorSignal => ('Poor Signal', Colors.amberAccent),
      ConnectionStatus.disconnected => ('Offline', Colors.redAccent),
      ConnectionStatus.error => ('Error', Colors.redAccent),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
