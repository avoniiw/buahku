import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../screens/cart_screen.dart';
import '../screens/customer_market_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/seller_dashboard_screen.dart';
import '../screens/seller_stock_screen.dart';

class BuahKuShell extends StatefulWidget {
  const BuahKuShell({super.key});

  @override
  State<BuahKuShell> createState() => _BuahKuShellState();
}

class _BuahKuShellState extends State<BuahKuShell> {
  bool _bodyReady = false;
  int _lastNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        setState(() {
          _bodyReady = true;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final market = context.watch<MarketplaceProvider>();
    final allowedMode = user?.isSeller == true
        ? AppMode.seller
        : AppMode.customer;
    if (market.mode != allowedMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<MarketplaceProvider>().setMode(allowedMode);
      });
    }
    final isCustomer = market.mode == AppMode.customer;
    final navItems = isCustomer ? _customerDestinations : _sellerDestinations;
    final roleLabel = user?.isSeller == true ? 'Pedagang' : 'Pelanggan';
    final roleIcon = user?.isSeller == true
        ? Icons.store_outlined
        : Icons.person_outline;
    if (market.notifications.length > _lastNotificationCount) {
      _lastNotificationCount = market.notifications.length;
      final notification = market.notifications.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(notification.message),
              action: SnackBarAction(
                label: 'Pesanan',
                onPressed: () =>
                    context.read<MarketplaceProvider>().setSelectedIndex(2),
              ),
            ),
          );
      });
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.eco, color: Color(0xFF2F8F46)),
            SizedBox(width: 8),
            Text('BuahKu', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(roleIcon, size: 18),
                label: Text(roleLabel),
                side: const BorderSide(color: Color(0xFFCFE3CB)),
                backgroundColor: const Color(0xFFE8F5E5),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<MarketplaceProvider>().loadMarketplace(),
        child: KeyedSubtree(
          key: ValueKey('${market.mode.name}-${market.selectedIndex}'),
          child: _bodyReady
              ? _ActiveScreen(
                  mode: market.mode,
                  selectedIndex: market.selectedIndex,
                )
              : const _LightweightDashboardShell(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: market.selectedIndex,
        destinations: navItems,
        onDestinationSelected: (index) {
          context.read<MarketplaceProvider>().setSelectedIndex(index);
        },
      ),
    );
  }

  static const _customerDestinations = [
    NavigationDestination(
      icon: Icon(Icons.storefront_outlined),
      selectedIcon: Icon(Icons.storefront),
      label: 'Beranda',
    ),
    NavigationDestination(
      icon: Icon(Icons.shopping_basket_outlined),
      selectedIcon: Icon(Icons.shopping_basket),
      label: 'Keranjang',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: 'Pesanan',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  static const _sellerDestinations = [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Dasbor',
    ),
    NavigationDestination(
      icon: Icon(Icons.inventory_2_outlined),
      selectedIcon: Icon(Icons.inventory_2),
      label: 'Stok',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_outlined),
      selectedIcon: Icon(Icons.assignment),
      label: 'Pesanan',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];
}

class _LightweightDashboardShell extends StatelessWidget {
  const _LightweightDashboardShell();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: SafeArea(
            child: Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveScreen extends StatelessWidget {
  const _ActiveScreen({required this.mode, required this.selectedIndex});

  final AppMode mode;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (mode == AppMode.customer) {
      return switch (selectedIndex) {
        0 => const CustomerMarketScreen(key: PageStorageKey('customer-home')),
        1 => const CartScreen(key: PageStorageKey('customer-cart')),
        2 => const OrdersScreen(
          key: PageStorageKey('customer-orders'),
          isSeller: false,
        ),
        _ => const ProfileScreen(key: PageStorageKey('customer-profile')),
      };
    }

    return switch (selectedIndex) {
      0 => const SellerDashboardScreen(key: PageStorageKey('seller-home')),
      1 => const SellerStockScreen(key: PageStorageKey('seller-stock')),
      2 => const OrdersScreen(
        key: PageStorageKey('seller-orders'),
        isSeller: true,
      ),
      _ => const ProfileScreen(key: PageStorageKey('seller-profile')),
    };
  }
}
