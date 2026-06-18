import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_config.freezed.dart';
part 'device_config.g.dart';

enum DeviceProtocol { mqtt, rest }

@freezed
class DeviceConfig with _$DeviceConfig {
  const factory DeviceConfig({
    required String id,
    required String name,
    required String ipAddress,
    required DeviceProtocol protocol,
  }) = _DeviceConfig;

  factory DeviceConfig.fromJson(Map<String, dynamic> json) => _$DeviceConfigFromJson(json);
}
