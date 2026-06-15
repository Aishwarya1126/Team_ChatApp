import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../../core/constants/app_constants.dart';

enum WebSocketStatus { disconnected, connecting, connected, error }

class WebSocketEvent {
  final String type;
  final Map<String, dynamic> data;
  const WebSocketEvent({required this.type, required this.data});
}

class WebSocketService {
  WebSocketChannel? _channel;
  StreamController<WebSocketEvent>? _controller;
  WebSocketStatus _status = WebSocketStatus.disconnected;
  Timer? _reconnectTimer;
  String? _currentRoomId;

  WebSocketStatus get status => _status;
  Stream<WebSocketEvent>? get events => _controller?.stream;

  Future<void> connect(String roomId) async {
    _currentRoomId = roomId;
    _controller ??= StreamController<WebSocketEvent>.broadcast();
    _status = WebSocketStatus.connecting;

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('${AppConstants.wsUrl}/?room=$roomId'),
      );
      _status = WebSocketStatus.connected;

      _channel!.stream.listen(
        (data) {
          _handleMessage(data.toString());
        },
        onError: (error) {
          _status = WebSocketStatus.error;
          _scheduleReconnect();
        },
        onDone: () {
          _status = WebSocketStatus.disconnected;
          _scheduleReconnect();
        },
      );
    } catch (e) {
      _status = WebSocketStatus.error;
      _scheduleReconnect();
    }
  }

  void _handleMessage(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final event = WebSocketEvent(
        type: json['type']?.toString() ?? 'message',
        data: json,
      );
      _controller?.add(event);
    } catch (_) {
      _controller?.add(WebSocketEvent(
        type: 'message',
        data: {'content': raw, 'raw': true},
      ));
    }
  }

  void sendMessage(Map<String, dynamic> payload) {
    if (_status == WebSocketStatus.connected && _channel != null) {
      _channel!.sink.add(jsonEncode(payload));
    }
  }

  void sendTyping(String userId, String roomId) {
    sendMessage({
      'type': 'typing',
      'userId': userId,
      'roomId': roomId,
    });
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(
      const Duration(milliseconds: AppConstants.wsReconnectDelay),
      () {
        if (_currentRoomId != null &&
            _status != WebSocketStatus.connected) {
          connect(_currentRoomId!);
        }
      },
    );
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _currentRoomId = null;
    await _channel?.sink.close();
    _channel = null;
    _status = WebSocketStatus.disconnected;
  }

  void dispose() {
    disconnect();
    _controller?.close();
    _controller = null;
  }
}
