import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import 'buah_api.dart';

class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? BuahApi.defaultBaseUrl;

  final http.Client _client;
  final String baseUrl;
  static const _timeout = Duration(seconds: 3);

  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String role,
    required String password,
  }) async {
    final response = await _client
        .post(
          _uri('/auth/register'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name,
            'email': email,
            'phone': phone,
            'role': role,
            'password': password,
          }),
        )
        .timeout(_timeout);

    return AppUser.fromJson(_decodeMap(response));
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _client
        .post(
          _uri('/auth/login'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(_timeout);

    return AppUser.fromJson(_decodeMap(response));
  }

  Future<AppUser> me(String token) async {
    final response = await _client
        .get(
          _uri('/auth/me'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(_timeout);

    return AppUser.fromJson(_decodeMap(response));
  }

  Future<void> logout(String token) async {
    await _client
        .post(
          _uri('/auth/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(_timeout);
  }

  Uri _uri(String path) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _messageFromBody(response.body);
      throw AuthException(
        message ?? 'Backend merespons ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['ok'] == false) {
      throw AuthException(decoded['message'] as String? ?? 'Auth gagal.');
    }
    final data = decoded is Map && decoded.containsKey('data')
        ? decoded['data']
        : decoded;
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const AuthException('Format data auth tidak sesuai.');
  }

  String? _messageFromBody(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        if (decoded['message'] is String) {
          return decoded['message'] as String;
        }
        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            return first.first.toString();
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
