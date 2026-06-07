import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/app_user.dart';
import 'buah_api.dart';

class FcmService {
  FcmService({BuahApi? api}) : _api = api ?? BuahApi();

  final BuahApi _api;
  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<void> registerDevice({required AppUser user, String? vendorId}) async {
    await FirebaseMessaging.instance.requestPermission();
    await FirebaseMessaging.instance.setAutoInitEnabled(true);

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      await _sendToken(token: token, user: user, vendorId: vendorId);
    }

    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh
        .listen((nextToken) {
          _sendToken(token: nextToken, user: user, vendorId: vendorId);
        });
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
  }

  Future<void> _sendToken({
    required String token,
    required AppUser user,
    String? vendorId,
  }) async {
    await _api.registerFcmDevice(
      token: token,
      role: user.isSeller ? 'seller' : 'customer',
      name: user.name,
      phone: user.phone,
      email: user.email,
      vendorId: vendorId,
    );
  }
}
