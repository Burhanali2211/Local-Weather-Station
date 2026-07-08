import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../domain/device_sensor_update.dart';
import '../domain/sensor_data.dart';

class WebSocketSensorService {
  WebSocketSensorService({required this.wsUrl});

  final String wsUrl;

  final _controller = StreamController<DeviceSensorUpdate>.broadcast();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  bool _disposed = false;
  int _reconnectDelaySeconds = 2;

  Stream<DeviceSensorUpdate> get stream => _controller.stream;

  void connect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    // runZonedGuarded catches SocketException thrown into the zone by IOWebSocketChannel
    runZonedGuarded(() {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _channel!.ready.then(
        (_) => _reconnectDelaySeconds = 2,
        onError: (_) => _scheduleReconnect(),
      );
      _subscription = _channel!.stream.listen(
        _onMessage,
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
    }, (_, __) => _scheduleReconnect());
  }

  void disconnect() {
    _disposed = true;
    _cleanup();
    if (!_controller.isClosed) _controller.close();
  }

  void reconnect() {
    if (_disposed) return;
    _cleanup();
    _reconnectDelaySeconds = 2;
    connect();
  }

  void _onMessage(dynamic message) {
    if (_controller.isClosed) return;
    try {
      final json = jsonDecode(message as String) as Map<String, dynamic>;
      if (json['type'] == 'sensor_update') {
        final dataMap = json['data'] as Map<String, dynamic>;
        final deviceId = dataMap['device_id'] as String? ?? 'default';
        final data = SensorData.fromJson(dataMap);
        _controller.add(DeviceSensorUpdate(deviceId: deviceId, data: data));
      }
    } catch (_) {
      // skip malformed frames
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _cleanup();
    _reconnectTimer = Timer(
      Duration(seconds: _reconnectDelaySeconds),
      connect,
    );
    // exponential backoff capped at 60 s
    _reconnectDelaySeconds = (_reconnectDelaySeconds * 2).clamp(2, 60);
  }

  void _cleanup() {
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _subscription = null;
    _channel = null;
  }
}
