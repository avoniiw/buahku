import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../screens/auth_screen.dart';
import 'buahku_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.loadRemote});

  final bool loadRemote;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _marketLoaded = false;
  bool _sessionRestoreStarted = false;
  bool _shellReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _sessionRestoreStarted) return;
      _sessionRestoreStarted = true;
      context.read<AuthProvider>().restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const _PreparingAppScreen();
    }

    if (!auth.isLoggedIn) {
      _marketLoaded = false;
      _shellReady = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<MarketplaceProvider>().connectRealtime(null);
      });
      return const AuthScreen();
    }

    if (!_shellReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _shellReady) return;
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          setState(() {
            _shellReady = true;
          });
        });
      });
      return const _PreparingAppScreen();
    }

    if (!_marketLoaded) {
      _marketLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final market = context.read<MarketplaceProvider>();
        final user = context.read<AuthProvider>().user;
        if (user?.isSeller ?? false) {
          market.setMode(AppMode.seller);
        } else {
          market.setMode(AppMode.customer);
        }
        market.connectRealtime(user);
        if (widget.loadRemote) {
          final marketplace = context.read<MarketplaceProvider>();
          for (final delay in const [
            Duration(seconds: 2),
            Duration(seconds: 6),
            Duration(seconds: 12),
          ]) {
            Future<void>.delayed(delay, () {
              if (!mounted || marketplace.isUsingRemote) return;
              marketplace.loadMarketplace();
            });
          }
        }
      });
    }

    return const BuahKuShell();
  }
}

class _PreparingAppScreen extends StatelessWidget {
  const _PreparingAppScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ),
    );
  }
}
