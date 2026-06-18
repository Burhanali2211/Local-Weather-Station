import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'sensor_providers.dart';
import '../domain/device_sensor_update.dart';

enum ConnectionStatus { connecting, connected, disconnected, reconnecting, poorSignal, error }

class ConnectionQualityNotifier extends StateNotifier<ConnectionStatus> {
  ConnectionQualityNotifier(this.ref) : super(ConnectionStatus.connecting) {
    _init();
  }

  final AutoDisposeStateNotifierProviderRef ref;
  Timer? _timer;
  DateTime? _lastMessageTime;

  void _init() {
    ref.listen<AsyncValue<DeviceSensorUpdate>>(sensorStreamProvider, (previous, next) {
      next.when(
        data: (data) {
          _lastMessageTime = DateTime.now();
          state = ConnectionStatus.connected;
        },
        loading: () {
          state = ConnectionStatus.connecting;
        },
        error: (e, st) {
          state = ConnectionStatus.error;
        },
      );
    }, fireImmediately: true);

    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_lastMessageTime != null && state != ConnectionStatus.error) {
        final diff = DateTime.now().difference(_lastMessageTime!);
        if (diff.inSeconds > 15) {
          if (state != ConnectionStatus.disconnected) {
            state = ConnectionStatus.disconnected;
          }
        } else if (diff.inSeconds > 5) {
          if (state != ConnectionStatus.poorSignal) {
            state = ConnectionStatus.poorSignal;
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final connectionQualityProvider =
    StateNotifierProvider.autoDispose<ConnectionQualityNotifier, ConnectionStatus>((ref) {
  return ConnectionQualityNotifier(ref);
});
