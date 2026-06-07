import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/auth_storage.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AppUser? initialUser, AuthStorage? storage})
    : _storage = storage ?? AuthStorage(),
      _user = initialUser {
    _isInitializing = initialUser == null;
  }

  final AuthStorage _storage;
  Future<void>? _googleInitialization;
  AppUser? _user;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get user => _user;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  Future<void> restoreSession() async {
    if (_user != null) {
      _isInitializing = false;
      notifyListeners();
      return;
    }

    try {
      _user = await _storage.readUser();
    } catch (_) {
      _errorMessage = 'Sesi login tidak bisa dibaca.';
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final account = await _findKnownAccount(email);
    if (account == null) {
      return _fail('Akun belum terdaftar. Silakan daftar terlebih dahulu.');
    }
    if (account.password != password) {
      return _fail('Password tidak sesuai.');
    }
    if (account.role != role) {
      final registeredRole = account.role == 'seller'
          ? 'Pedagang'
          : 'Pelanggan';
      return _fail('Akun ini terdaftar sebagai $registeredRole.');
    }

    final user = _localUserFromEmail(
      email: account.email,
      name: account.name,
      phone: account.phone,
      role: account.role,
    );
    await _setUser(user);
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String role,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanEmail = email.trim();
    final existingAccount = await _findKnownAccount(cleanEmail);
    if (existingAccount != null) {
      return _fail('Email ini sudah terdaftar. Silakan masuk.');
    }

    final account = LocalAuthAccount(
      name: name.trim().isEmpty ? _nameFromEmail(cleanEmail) : name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      role: role,
      password: password,
    );
    await _storage.saveAccount(account);

    final user = _localUserFromEmail(
      email: account.email,
      name: account.name,
      phone: account.phone,
      role: account.role,
    );
    await _setUser(user);
    return true;
  }

  Future<bool> signInWithGoogle({required String role}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ensureGoogleInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return _fail('Google Sign-In belum didukung di platform ini.');
      }

      final googleUser = await GoogleSignIn.instance.authenticate();
      final email = googleUser.email.trim();
      final account = await _findKnownAccount(email);
      if (account != null && account.role != role) {
        final registeredRole = account.role == 'seller'
            ? 'Pedagang'
            : 'Pelanggan';
        return _fail('Akun Google ini terdaftar sebagai $registeredRole.');
      }

      final nextAccount =
          account ??
          LocalAuthAccount(
            name: googleUser.displayName?.trim().isNotEmpty == true
                ? googleUser.displayName!.trim()
                : _nameFromEmail(email),
            email: email,
            phone: '',
            role: role,
            password: '',
          );
      if (account == null) {
        await _storage.saveAccount(nextAccount);
      }

      final user = _localUserFromEmail(
        email: nextAccount.email,
        name: nextAccount.name,
        phone: nextAccount.phone,
        role: nextAccount.role,
      );
      await _setUser(user);
      return true;
    } on GoogleSignInException catch (error) {
      return _fail(_googleErrorMessage(error));
    } catch (_) {
      return _fail(
        'Google Sign-In gagal. Pastikan konfigurasi OAuth Android sudah benar.',
      );
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    final currentUser = _user;
    if (currentUser == null) {
      return _fail('Sesi pengguna tidak ditemukan.');
    }

    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return _fail('Nama wajib diisi.');
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final account = await _findKnownAccount(currentUser.email);
    final updatedUser = currentUser.copyWith(
      name: cleanName,
      phone: phone.trim(),
    );
    if (account != null) {
      await _storage.replaceAccount(
        currentEmail: currentUser.email,
        account: account.copyWith(
          name: updatedUser.name,
          phone: updatedUser.phone,
        ),
      );
    }

    await _setUser(updatedUser);
    return true;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final currentUser = _user;
    if (currentUser == null) {
      return _fail('Sesi pengguna tidak ditemukan.');
    }
    if (newPassword.length < 6) {
      return _fail('Password baru minimal 6 karakter.');
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final account = await _findKnownAccount(currentUser.email);
    if (account == null) {
      return _fail('Akun belum ditemukan.');
    }
    if (account.password.isNotEmpty && account.password != currentPassword) {
      return _fail('Password lama tidak sesuai.');
    }

    await _storage.replaceAccount(
      currentEmail: currentUser.email,
      account: account.copyWith(password: newPassword),
    );
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Login email/password lokal tetap harus bisa logout walau Google gagal.
    }
    await _storage.clear();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _setUser(AppUser user) async {
    await _storage.saveUser(user);
    _user = user;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  bool _fail(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
    return false;
  }

  Future<LocalAuthAccount?> _findKnownAccount(String email) async {
    final storedAccount = await _storage.findAccount(email);
    if (storedAccount != null) return storedAccount;

    final normalizedEmail = email.trim().toLowerCase();
    for (final account in _defaultAccounts) {
      if (account.email.toLowerCase() == normalizedEmail) {
        return account;
      }
    }
    return null;
  }

  Future<void> _ensureGoogleInitialized() {
    return _googleInitialization ??= GoogleSignIn.instance.initialize();
  }

  String _googleErrorMessage(GoogleSignInException error) {
    final description = error.description?.trim();
    if (description != null && description.isNotEmpty) {
      return 'Google Sign-In gagal: $description';
    }
    return 'Google Sign-In dibatalkan atau gagal.';
  }

  AppUser _localUserFromEmail({
    required String email,
    required String name,
    String phone = '',
    required String role,
  }) {
    return AppUser(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      email: email.trim(),
      phone: phone,
      role: role,
      token: 'local-${DateTime.now().microsecondsSinceEpoch}',
    );
  }

  String _nameFromEmail(String email) {
    final value = email.split('@').first.replaceAll('.', ' ').trim();
    if (value.isEmpty) return 'Pengguna BuahKu';
    return value
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

const _defaultAccounts = <LocalAuthAccount>[
  LocalAuthAccount(
    name: 'Ibu Sari',
    email: 'ibu.sari@buahku.test',
    phone: '0813-2000-3500',
    role: 'customer',
    password: 'password',
  ),
  LocalAuthAccount(
    name: 'Pak Joko',
    email: 'pak.joko@buahku.test',
    phone: '0812-2407-0960',
    role: 'seller',
    password: 'password',
  ),
];
