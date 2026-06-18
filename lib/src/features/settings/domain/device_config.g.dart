// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DeviceConfigImpl _$$DeviceConfigImplFromJson(Map<String, dynamic> json) =>
    _$DeviceConfigImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      ipAddress: json['ipAddress'] as String,
      protocol: $enumDecode(_$DeviceProtocolEnumMap, json['protocol']),
    );

Map<String, dynamic> _$$DeviceConfigImplToJson(_$DeviceConfigImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'ipAddress': instance.ipAddress,
      'protocol': _$DeviceProtocolEnumMap[instance.protocol]!,
    };

const _$DeviceProtocolEnumMap = {
  DeviceProtocol.mqtt: 'mqtt',
  DeviceProtocol.rest: 'rest',
};
