import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/device_config.dart';

const _devicesKey = 'configured_devices';

class SettingsRepository {
  SettingsRepository(this._prefs);
  final SharedPreferences _prefs;

  List<DeviceConfig> getDevices() {
    final devicesJson = _prefs.getStringList(_devicesKey) ?? [];
    return devicesJson
        .map((jsonStr) => DeviceConfig.fromJson(jsonDecode(jsonStr)))
        .toList();
  }

  Future<void> saveDevice(DeviceConfig device) async {
    final devices = getDevices();
    final index = devices.indexWhere((d) => d.id == device.id);
    if (index >= 0) {
      devices[index] = device;
    } else {
      devices.add(device);
    }
    await _saveDevices(devices);
  }

  Future<void> removeDevice(String id) async {
    final devices = getDevices();
    devices.removeWhere((d) => d.id == id);
    await _saveDevices(devices);
  }

  Future<void> _saveDevices(List<DeviceConfig> devices) async {
    final devicesJson = devices
        .map((device) => jsonEncode(device.toJson()))
        .toList();
    await _prefs.setStringList(_devicesKey, devicesJson);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsRepository(prefs);
});

final configuredDevicesProvider = Provider<List<DeviceConfig>>((ref) {
  return ref.watch(settingsRepositoryProvider).getDevices();
});
