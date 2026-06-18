import 'dart:convert';
import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/config/app_config.dart';

import '../alerts/alert_model.dart';
import '../alerts/alert_service.dart';
import '../data/websocket_sensor_service.dart';
import '../domain/device_model.dart';
import '../domain/device_sensor_update.dart';
import '../domain/sensor_data.dart';
import 'connection_quality_service.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/device_config.dart';

String _formatDeviceName(String id) {
  if (id == 'default') return 'Main Sensor';
  return id.split('_').map((w) => w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1)).join(' ');
}

class SensorHistoryBuffer extends StateNotifier<List<SensorData>> {
  SensorHistoryBuffer() : super(const []);

  static const _maxSize = 20;

  void add(SensorData data) {
    final next = [...state, data];
    state = next.length > _maxSize ? next.sublist(next.length - _maxSize) : next;
  }
}

final sensorHistoryBufferProvider =
    StateNotifierProvider.family<SensorHistoryBuffer, List<SensorData>, String>((ref, deviceId) {
  final notifier = SensorHistoryBuffer();
  final service = ref.watch(sensorWebSocketServiceProvider);
  final sub = service.stream.listen((update) {
    if (update.deviceId == deviceId || (deviceId == 'default' && update.deviceId.isEmpty)) {
      notifier.add(update.data);
    }
  });
  ref.onDispose(sub.cancel);
  return notifier;
});

final sensorWebSocketServiceProvider =
    Provider<WebSocketSensorService>((ref) {
  final config = ref.watch(appConfigProvider);
  final wsBase = config.fastApiBaseUrl
      .replaceFirst('http://', 'ws://')
      .replaceFirst('https://', 'wss://');
  final wsUrl = '$wsBase/ws';

  final service = WebSocketSensorService(wsUrl: wsUrl);
  service.connect();
  ref.onDispose(service.disconnect);
  return service;
});

final sensorStreamProvider = StreamProvider.autoDispose<DeviceSensorUpdate>((ref) {
  return ref.watch(sensorWebSocketServiceProvider).stream;
});

final devicesRestProvider = FutureProvider.autoDispose<Map<String, DeviceModel>>((ref) async {
  final config = ref.watch(appConfigProvider);
  final response = await http
      .get(Uri.parse('${config.fastApiBaseUrl}/devices'))
      .timeout(const Duration(seconds: 10));
  if (response.statusCode == 200) {
    final map = jsonDecode(response.body) as Map<String, dynamic>;
    final result = <String, DeviceModel>{};
    for (final entry in map.entries) {
      final data = SensorData.fromJson(entry.value as Map<String, dynamic>);
      result[entry.key] = DeviceModel(
        deviceId: entry.key,
        deviceName: _formatDeviceName(entry.key),
        location: _formatDeviceName(entry.key),
        lastSeen: DateTime.parse(data.timestamp.isEmpty ? DateTime.now().toIso8601String() : data.timestamp).toLocal(),
        connectionState: ConnectionStatus.connected,
        batteryLevel: 100.0,
        sensorData: data,
      );
    }
    return result;
  }
  throw Exception('GET /devices failed: ${response.statusCode}');
});

class DevicesNotifier extends StateNotifier<AsyncValue<Map<String, DeviceModel>>> {
  DevicesNotifier(this.ref) : super(const AsyncValue.loading()) {
    _init();
  }

  final AutoDisposeStateNotifierProviderRef ref;

  Timer? _pollingTimer;

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    Map<String, DeviceModel> currentDevices = {};
    try {
      currentDevices = await ref.read(devicesRestProvider.future);
    } catch (e) {
      // Backend might be offline; continue with empty map so local devices can still load
    }
    
    // Initial fetch for local devices
    await _pollLocalDevices(currentDevices);
    state = AsyncValue.data(currentDevices);

    // Setup periodic polling for local and demo devices
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (state.valueOrNull != null) {
        final map = Map<String, DeviceModel>.from(state.value!);
        await _pollLocalDevices(map);
        state = AsyncValue.data(map);
      }
    });

    ref.listen<AsyncValue<DeviceSensorUpdate>>(sensorStreamProvider, (previous, next) {
      next.whenData((update) {
        if (state.valueOrNull != null) {
          final currentMap = Map<String, DeviceModel>.from(state.value!);
          final deviceId = update.deviceId;
          final existing = currentMap[deviceId];
          
          currentMap[deviceId] = DeviceModel(
            deviceId: deviceId,
            deviceName: existing?.deviceName ?? _formatDeviceName(deviceId),
            location: existing?.location ?? _formatDeviceName(deviceId),
            lastSeen: DateTime.now(),
            connectionState: ConnectionStatus.connected,
            batteryLevel: existing?.batteryLevel ?? 100.0,
            sensorData: update.data,
          );
          state = AsyncValue.data(currentMap);
        }
      });
    });
  }

  Future<void> _pollLocalDevices(Map<String, DeviceModel> currentMap) async {
    final configuredDevices = ref.read(configuredDevicesProvider);
    final random = Random();

    for (final device in configuredDevices) {
      if (device.protocol == DeviceProtocol.rest) {
        final mockIps = ['demo.local', '192.168.1.50', '192.168.1.101'];
        if (mockIps.contains(device.ipAddress)) {
          // Generate fake data for Demo Device
          final fakeData = SensorData(
            indoorTemperature: 20.0 + random.nextDouble() * 5.0,
            indoorHumidity: 40.0 + random.nextDouble() * 20.0,
            pressure: 1010.0 + random.nextDouble() * 10.0,
            co2: 400.0 + random.nextDouble() * 200.0,
            pm25: 10.0 + random.nextDouble() * 15.0,
            timestamp: DateTime.now().toIso8601String(),
          );
          currentMap[device.id] = DeviceModel(
            deviceId: device.id,
            deviceName: device.name,
            location: device.name,
            lastSeen: DateTime.now(),
            connectionState: ConnectionStatus.connected,
            batteryLevel: 100.0,
            sensorData: fakeData,
          );
        } else {
          try {
            final response = await http.get(Uri.parse('http://${device.ipAddress}/data')).timeout(const Duration(seconds: 3));
            if (response.statusCode == 200) {
              final data = SensorData.fromJson(jsonDecode(response.body));
              currentMap[device.id] = DeviceModel(
                deviceId: device.id,
                deviceName: device.name,
                location: device.name,
                lastSeen: DateTime.now(),
                connectionState: ConnectionStatus.connected,
                batteryLevel: 100.0,
                sensorData: data,
              );
            }
          } catch (_) {
            // Silently ignore unreachable local devices
          }
        }
      }
    }
  }
}

final devicesProvider = StateNotifierProvider.autoDispose<DevicesNotifier, AsyncValue<Map<String, DeviceModel>>>((ref) {
  return DevicesNotifier(ref);
});

final activeAlertsProvider = Provider.autoDispose.family<List<SensorAlert>, String>((ref, deviceId) {
  final devicesAsync = ref.watch(devicesProvider);
  return devicesAsync.maybeWhen(
    data: (devices) {
      final device = devices[deviceId];
      if (device != null) {
        return AlertService.evaluate(device.sensorData);
      }
      return const <SensorAlert>[];
    },
    orElse: () => const <SensorAlert>[],
  );
});
