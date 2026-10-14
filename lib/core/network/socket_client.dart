import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../constants/api_endpoints.dart';

/// Thin WebSocket wrapper used by the live queue (patient tracker + assistant control).
class SocketClient {
  WebSocketChannel? _channel;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  Timer? _retry;
  bool _closed = false;
  String? _topic;

  Stream<Map<String, dynamic>> get events => _controller.stream;

  void connect({required String topic, String? token}) {
    _topic = topic;
    _closed = false;
    final uri = Uri.parse('${ApiEndpoints.socketUrl}?topic=$topic'
        '${token != null ? '&token=$token' : ''}');
    _channel = WebSocketChannel.connect(uri);
    _channel!.stream.listen(
      (raw) {
        try {
          final decoded = jsonDecode(raw as String);
          if (decoded is Map<String, dynamic>) _controller.add(decoded);
        } catch (_) {}
      },
      onDone: _scheduleReconnect,
      onError: (_) => _scheduleReconnect(),
    );
  }

  void send(Map<String, dynamic> message) =>
      _channel?.sink.add(jsonEncode(message));

  void _scheduleReconnect() {
    if (_closed || _topic == null) return;
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), () => connect(topic: _topic!));
  }

  Future<void> dispose() async {
    _closed = true;
    _retry?.cancel();
    await _channel?.sink.close();
    await _controller.close();
  }
}
