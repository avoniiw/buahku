import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/app_user.dart';
import '../models/realtime_notification.dart';
import 'buah_api.dart';

class RealtimeService {
  RealtimeService({BuahApi? api}) : _api = api ?? BuahApi();

  final BuahApi _api;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;

  bool get isConnected => _channel != null;

  void connect({
    required AppUser user,
    String? sellerVendorId,
    required void Function(RealtimeNotification notification) onNotification,
    required void Function(String message) onStatus,
  }) {
    disconnect();

    try {
      final channel = WebSocketChannel.connect(_api.websocketUri);
      _channel = channel;
      final channelNames = user.isSeller
          ? {
              if (sellerVendorId != null && sellerVendorId.trim().isNotEmpty)
                'seller.${_channelKey(sellerVendorId)}',
            }
          : {
              'customer.${_customerKey(user.name)}',
              if (user.phone.trim().isNotEmpty)
                'customer-phone.${_phoneKey(user.phone)}',
            };

      if (channelNames.isEmpty) {
        onStatus('Realtime belum punya channel.');
        return;
      }

      _subscription = channel.stream.listen(
        (raw) {
          final decoded = _decode(raw);
          final event = decoded['event'] as String? ?? '';
          if (event == 'pusher:connection_established') {
            for (final channelName in channelNames) {
              channel.sink.add(
                jsonEncode({
                  'event': 'pusher:subscribe',
                  'data': {'channel': channelName},
                }),
              );
            }
            onStatus(
              user.isSeller
                  ? 'Realtime aktif untuk pesanan lapak.'
                  : 'Realtime aktif untuk pesanan ${user.name}.',
            );
            return;
          }

          if (event == 'pusher_internal:subscription_succeeded') {
            onStatus('Realtime tersambung.');
            return;
          }

          if (event == 'pusher:ping') {
            channel.sink.add(jsonEncode({'event': 'pusher:pong'}));
            return;
          }

          if (event == 'order.confirmed') {
            final data = _decode(decoded['data']);
            onNotification(
              RealtimeNotification(
                orderId: data['id'] as String? ?? '',
                title: 'Pesanan dikonfirmasi',
                message:
                    data['message'] as String? ??
                    'Pesanan kamu sudah dikonfirmasi pedagang.',
                createdAt: DateTime.now(),
                status: data['status'] as String?,
              ),
            );
          }

          if (event == 'order.created') {
            final data = _decode(decoded['data']);
            onNotification(
              RealtimeNotification(
                orderId: data['id'] as String? ?? '',
                title: 'Pesanan baru',
                message:
                    data['message'] as String? ??
                    'Ada pesanan baru masuk ke lapak kamu.',
                createdAt: DateTime.now(),
                status: data['status'] as String?,
              ),
            );
          }
        },
        onError: (_) => onStatus('Realtime belum tersambung.'),
        onDone: () => onStatus('Realtime terputus.'),
      );
    } catch (_) {
      onStatus('Realtime belum tersambung.');
    }
  }

  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Map<String, dynamic> _decode(Object? raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return const {};
  }
}

String _customerKey(String value) {
  final key = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return key.isEmpty ? 'pelanggan' : key;
}

String _phoneKey(String value) {
  final key = value.replaceAll(RegExp(r'[^0-9]+'), '');
  return key.isEmpty ? 'nomor' : key;
}

String _channelKey(String value) {
  final key = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_-]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return key.isEmpty ? 'lapak' : key;
}
