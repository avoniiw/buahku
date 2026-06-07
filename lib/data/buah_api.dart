import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/marketplace_models.dart';

class BuahApi {
  BuahApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl;

  final http.Client _client;
  final String baseUrl;

  static const reverbAppKey = String.fromEnvironment(
    'REVERB_APP_KEY',
    defaultValue: 'j78fnlghvalytmqewj7o',
  );

  static String get defaultBaseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredUrl.isNotEmpty) {
      return configuredUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.0.11:8000/api';
    }
    return 'http://localhost:8000/api';
  }

  Uri get websocketUri {
    final apiUri = Uri.parse(baseUrl);
    final scheme = apiUri.scheme == 'https' ? 'wss' : 'ws';
    return Uri(
      scheme: scheme,
      host: apiUri.host,
      port: 8080,
      path: '/app/$reverbAppKey',
      queryParameters: const {
        'protocol': '7',
        'client': 'buahku-flutter',
        'version': '1.0.0',
        'flash': 'false',
      },
    );
  }

  Future<MarketplaceSnapshot> loadSnapshot() async {
    final productsResponse = await _client
        .get(_uri('/products'))
        .timeout(const Duration(seconds: 3));
    final vendorsResponse = await _client
        .get(_uri('/vendors'))
        .timeout(const Duration(seconds: 3));
    final ordersResponse = await _client
        .get(_uri('/orders'))
        .timeout(const Duration(seconds: 3));
    final reviewsResponse = await _client
        .get(_uri('/ratings'))
        .timeout(const Duration(seconds: 3));

    final productsJson = _decodeList(productsResponse);
    final vendorsJson = _decodeList(vendorsResponse);
    final ordersJson = _decodeList(ordersResponse);
    final reviewsJson = _decodeList(reviewsResponse);

    return MarketplaceSnapshot(
      products: productsJson.map(FruitProduct.fromJson).toList(),
      vendors: vendorsJson.map(Vendor.fromJson).toList(),
      orders: ordersJson.map(BuahOrder.fromJson).toList(),
      reviews: reviewsJson.map(VendorReview.fromJson).toList(),
    );
  }

  Future<BuahOrder> createOrder({
    required String customerName,
    required String phone,
    required String address,
    required String note,
    required String paymentMethod,
    required List<OrderItem> items,
    required int subtotal,
    required int serviceFee,
    required int deliveryFee,
  }) async {
    final response = await _client
        .post(
          _uri('orders'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'customerName': customerName,
            'phone': phone,
            'address': address,
            'note': note,
            'paymentMethod': paymentMethod,
            'items': items.map((item) => item.toJson()).toList(),
            'subtotal': subtotal,
            'serviceFee': serviceFee,
            'deliveryFee': deliveryFee,
          }),
        )
        .timeout(const Duration(seconds: 2));

    final data = _decodeMap(response);
    return BuahOrder.fromJson(data);
  }

  Future<FruitProduct> updateStock({
    required String productId,
    required double stockKg,
  }) async {
    final response = await _client
        .patch(
          _uri('products', {'id': productId}),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'stockKg': stockKg}),
        )
        .timeout(const Duration(seconds: 4));

    final data = _decodeMap(response);
    return FruitProduct.fromJson(data);
  }

  Future<FruitProduct> createProduct({
    required FruitProduct product,
    required Vendor vendor,
  }) async {
    final response = await _client
        .post(
          _uri('products'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            ...product.toJson(),
            'vendorId': vendor.id,
            'vendorName': vendor.name,
            'vendorMarket': vendor.market,
            'vendorPhone': vendor.phone,
          }),
        )
        .timeout(const Duration(seconds: 4));

    final data = _decodeMap(response);
    return FruitProduct.fromJson(data);
  }

  Future<BuahOrder> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    final response = await _client
        .patch(
          _uri('orders', {'id': orderId}),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 4));

    final data = _decodeMap(response);
    return BuahOrder.fromJson(data);
  }

  Future<void> deleteOrder(String orderId) async {
    final response = await _client
        .delete(_uri('orders', {'id': orderId}))
        .timeout(const Duration(seconds: 4));

    _decodeMap(response);
  }

  Future<void> registerFcmDevice({
    required String token,
    required String role,
    required String name,
    required String phone,
    required String email,
    String? vendorId,
  }) async {
    final response = await _client
        .post(
          _uri('devices'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'token': token,
            'role': role,
            'name': name,
            'phone': phone,
            'email': email,
            'vendorId': vendorId,
          }),
        )
        .timeout(const Duration(seconds: 4));

    _decodeMap(response);
  }

  Future<Vendor> rateVendor({
    required String vendorId,
    required String orderId,
    required String customerName,
    required int rating,
    required String comment,
  }) async {
    final response = await _client
        .post(
          _uri('vendors/$vendorId/ratings'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'orderId': orderId,
            'customerName': customerName,
            'rating': rating,
            'comment': comment,
          }),
        )
        .timeout(const Duration(seconds: 4));

    final data = _decodeMap(response);
    return Vendor.fromJson(data);
  }

  Uri _uri(String path, [Map<String, String> params = const {}]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    var uri = Uri.parse('$normalizedBase$normalizedPath');
    if (params.containsKey('id')) {
      final id = Uri.encodeComponent(params['id']!);
      uri = Uri.parse('$normalizedBase$normalizedPath/$id');
    }
    return uri;
  }

  List<Map<String, dynamic>> _decodeList(http.Response response) {
    final data = _decodeBody(response);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    throw ApiException('Format data dari backend tidak sesuai.');
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    final data = _decodeBody(response);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw ApiException('Format data dari backend tidak sesuai.');
  }

  Object? _decodeBody(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['message'] is String) {
          throw ApiException(decoded['message'] as String);
        }
      } on FormatException {
        // Fall through to the generic response below.
      }
      throw ApiException('Backend merespons ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['ok'] == false) {
      throw ApiException(decoded['message'] as String? ?? 'Backend gagal.');
    }
    if (decoded is Map && decoded.containsKey('data')) {
      return decoded['data'];
    }
    return decoded;
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
