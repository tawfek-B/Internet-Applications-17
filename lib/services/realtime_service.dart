import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  PusherChannelsFlutter? pusher;
  String? _token;

  Future<void> init({
    required String token,
    required String host,
    required int port,
    required String authBaseUrl,
  }) async {
    _token = token;

    pusher = PusherChannelsFlutter.getInstance();

    await pusher!.init(
      apiKey: "reverb-key", // ← change this later to your real REVERB_APP_KEY
      cluster: "mt1",
      // These are the correct parameter names for most current versions
      authEndpoint: "$authBaseUrl/broadcasting/auth",
      onAuthorizer: (channelName, socketId, options) async {
        return await _authorize(channelName, socketId, authBaseUrl);
      },
    );

    // Manually set the WebSocket host & port (works better with Reverb)
    await pusher!.connect();
  }

  Future<Map<String, dynamic>> _authorize(
    String channelName,
    String socketId,
    String authBaseUrl,
  ) async {
    final response = await http.post(
      Uri.parse("$authBaseUrl/broadcasting/auth"),
      headers: {
        "Authorization": "Bearer $_token",
        "Content-Type": "application/x-www-form-urlencoded",
        "Accept": "application/json",
      },
      body: {"socket_id": socketId, "channel_name": channelName},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Broadcast auth failed: ${response.body}");
    }
  }

  Future<void> subscribeToOrder(
    int orderId,
    void Function(Map<String, dynamic>) onStatusChanged,
  ) async {
    await pusher?.subscribe(
      channelName: "private-orders.$orderId",
      onEvent: (event) {
        if (event.eventName == "order.status.changed") {
          final data = jsonDecode(event.data!);
          onStatusChanged(Map<String, dynamic>.from(data));
        }
      },
    );
  }

  Future<void> subscribeToAdminOrders(
    void Function(Map<String, dynamic>) onEvent,
  ) async {
    await pusher?.subscribe(
      channelName: "private-admin.orders",
      onEvent: (event) {
        if (event.eventName == "order.status.changed" ||
            event.eventName == "order.created") {
          final data = jsonDecode(event.data!);
          onEvent(Map<String, dynamic>.from(data));
        }
      },
    );
  }
}
