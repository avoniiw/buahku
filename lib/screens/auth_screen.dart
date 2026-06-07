import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/buah_api.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController(text: 'ibu.sari@buahku.test');
  final _phoneController = TextEditingController(text: '0813-2000-3500');
  final _passwordController = TextEditingController(text: 'password');

  bool _isRegister = false;
  String _role = 'customer';
  bool _obscurePassword = true;

  bool get _isSellerLogin => _role == 'seller';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              shrinkWrap: true,
              children: [
                const SizedBox(height: 18),
                const _AuthHeader(),
                const SizedBox(height: 22),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isRegister ? 'Daftar akun' : 'Masuk akun',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isRegister
                                ? 'Buat akun BuahKu sesuai peran kamu.'
                                : 'Gunakan email dan password untuk melanjutkan.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          _RoleSelector(
                            role: _role,
                            enabled: !auth.isLoading,
                            onChanged: _setRole,
                          ),
                          const SizedBox(height: 14),
                          if (_isRegister) ...[
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline),
                                labelText: 'Nama lengkap',
                              ),
                              validator: (value) {
                                if (!_isRegister) return null;
                                return value == null || value.trim().isEmpty
                                    ? 'Nama wajib diisi'
                                    : null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.phone_outlined),
                                labelText: 'Nomor HP',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.email_outlined),
                              labelText: 'Email',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email wajib diisi';
                              }
                              if (!value.contains('@')) {
                                return 'Format email belum valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.lock_outline),
                              labelText: 'Password',
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Tampilkan password'
                                    : 'Sembunyikan password',
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password wajib diisi';
                              }
                              if (_isRegister && value.length < 6) {
                                return 'Password minimal 6 karakter';
                              }
                              return null;
                            },
                          ),
                          if (auth.errorMessage != null) ...[
                            const SizedBox(height: 12),
                            _ErrorBox(message: auth.errorMessage!),
                          ],
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: auth.isLoading ? null : _submit,
                            icon: auth.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    _isRegister
                                        ? Icons.person_add_alt
                                        : Icons.login,
                                  ),
                            label: Text(
                              _isRegister
                                  ? (_isSellerLogin
                                        ? 'Daftar sebagai Pedagang'
                                        : 'Daftar sebagai Pelanggan')
                                  : (_isSellerLogin
                                        ? 'Masuk Pedagang'
                                        : 'Masuk Pelanggan'),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: auth.isLoading ? null : _googleSignIn,
                            icon: const Icon(Icons.account_circle_outlined),
                            label: Text(
                              _isSellerLogin
                                  ? 'Google sebagai Pedagang'
                                  : 'Google sebagai Pelanggan',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _AuthModePrompt(
                            isRegister: _isRegister,
                            enabled: !auth.isLoading,
                            onTap: _toggleAuthMode,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'API: ${BuahApi.defaultBaseUrl}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setRole(String role) {
    setState(() {
      _role = role;
      if (!_isRegister) {
        _emailController.text = role == 'seller'
            ? 'pak.joko@buahku.test'
            : 'ibu.sari@buahku.test';
      }
      if (_isRegister && _nameController.text.trim().isEmpty) {
        _phoneController.text = role == 'seller'
            ? '0812-2407-0960'
            : '0813-2000-3500';
      }
    });
  }

  void _toggleAuthMode() {
    setState(() {
      _isRegister = !_isRegister;
      _formKey.currentState?.reset();
      if (!_isRegister) {
        _emailController.text = _role == 'seller'
            ? 'pak.joko@buahku.test'
            : 'ibu.sari@buahku.test';
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    if (_isRegister) {
      await auth.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _role,
        password: _passwordController.text,
      );
    } else {
      await auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _role,
      );
    }
  }

  Future<void> _googleSignIn() async {
    FocusScope.of(context).unfocus();
    await context.read<AuthProvider>().signInWithGoogle(role: _role);
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.role,
    required this.enabled,
    required this.onChanged,
  });

  final String role;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'customer',
          icon: Icon(Icons.person_outline),
          label: Text('Pelanggan'),
        ),
        ButtonSegment(
          value: 'seller',
          icon: Icon(Icons.store_outlined),
          label: Text('Pedagang'),
        ),
      ],
      selected: {role},
      onSelectionChanged: enabled ? (value) => onChanged(value.first) : null,
    );
  }
}

class _AuthModePrompt extends StatelessWidget {
  const _AuthModePrompt({
    required this.isRegister,
    required this.enabled,
    required this.onTap,
  });

  final bool isRegister;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final prefix = isRegister ? 'Sudah punya akun?' : 'Belum punya akun?';
    final action = isRegister ? 'Masuk sekarang' : 'Daftar sekarang';

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            prefix,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        TextButton(onPressed: enabled ? onTap : null, child: Text(action)),
      ],
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFDFF5E5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.eco, color: Color(0xFF2F8F46), size: 38),
        ),
        const SizedBox(height: 12),
        Text(
          'BuahKu',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'Marketplace buah lokal Indramayu',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
