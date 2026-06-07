import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class AuthStorage {
  static const _userKey = 'buahku.auth.user';
  static const _accountsKey = 'buahku.auth.accounts';

  Future<AppUser?> readUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppUser.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      await clear();
    }
    return null;
  }

  Future<void> saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<List<LocalAuthAccount>> readAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map(
              (item) =>
                  LocalAuthAccount.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } catch (_) {
      await prefs.remove(_accountsKey);
    }
    return const [];
  }

  Future<LocalAuthAccount?> findAccount(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await readAccounts();
    for (final account in accounts) {
      if (account.email.toLowerCase() == normalizedEmail) {
        return account;
      }
    }
    return null;
  }

  Future<void> saveAccount(LocalAuthAccount account) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await readAccounts();
    final filtered = accounts
        .where(
          (item) => item.email.toLowerCase() != account.email.toLowerCase(),
        )
        .toList();
    filtered.add(account);
    await prefs.setString(
      _accountsKey,
      jsonEncode(filtered.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> replaceAccount({
    required String currentEmail,
    required LocalAuthAccount account,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedCurrent = currentEmail.trim().toLowerCase();
    final normalizedNext = account.email.trim().toLowerCase();
    final accounts = await readAccounts();
    final filtered = accounts.where((item) {
      final email = item.email.toLowerCase();
      return email != normalizedCurrent && email != normalizedNext;
    }).toList();
    filtered.add(account);
    await prefs.setString(
      _accountsKey,
      jsonEncode(filtered.map((item) => item.toJson()).toList()),
    );
  }
}

class LocalAuthAccount {
  const LocalAuthAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.password,
  });

  final String name;
  final String email;
  final String phone;
  final String role;
  final String password;

  factory LocalAuthAccount.fromJson(Map<String, dynamic> json) {
    return LocalAuthAccount(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: json['role'] as String? ?? 'customer',
      password: json['password'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'password': password,
    };
  }

  LocalAuthAccount copyWith({String? name, String? phone, String? password}) {
    return LocalAuthAccount(
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      password: password ?? this.password,
    );
  }
}
