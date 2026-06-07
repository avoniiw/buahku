import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/vendor_card.dart';
import 'vendor_products_screen.dart';

class CustomerMarketScreen extends StatefulWidget {
  const CustomerMarketScreen({super.key});

  @override
  State<CustomerMarketScreen> createState() => _CustomerMarketScreenState();
}

class _CustomerMarketScreenState extends State<CustomerMarketScreen> {
  final _searchController = TextEditingController();
  bool _contentReady = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      context.read<MarketplaceProvider>().setSearchQuery(
        _searchController.text,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          _contentReady = true;
        });
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final vendors = market.filteredVendors;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(
            children: [
              MarketHero(cartCount: market.cartItemCount),
              const SizedBox(height: 14),
              NoticeBanner(
                message: market.notice,
                connected: market.isUsingRemote,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Cari toko, buah, atau area pasar',
                ),
              ),
              const SizedBox(height: 20),
              if (!_contentReady)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    ),
                  ),
                )
              else ...[
                SectionHeader(
                  title: 'Pilih toko buah',
                  actionLabel: '${vendors.length} toko',
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        if (_contentReady && vendors.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off,
                title: 'Toko tidak ditemukan',
                message: 'Coba kata kunci lain atau cari nama buahnya.',
              ),
            ),
          )
        else if (_contentReady)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.builder(
              itemCount: vendors.length,
              itemBuilder: (context, index) {
                final vendor = vendors[index];
                final productCount = market.productsForVendor(vendor).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VendorCard(
                    vendor: vendor,
                    productCount: productCount,
                    onTap: () => _openVendor(context, vendor),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _openVendor(BuildContext context, Vendor vendor) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VendorProductsScreen(vendor: vendor),
      ),
    );
  }
}

class MarketHero extends StatelessWidget {
  const MarketHero({super.key, required this.cartCount});

  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1F7A3B),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pilih toko buah lokal Indramayu',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.storefront,
                  color: Color(0xFF1F2937),
                  size: 34,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Buka lapak pedagang, pilih buah yang tersedia, lalu checkout dari keranjang.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              HeroMetric(
                icon: Icons.inventory_2_outlined,
                label: 'Stok real',
                value: 'Harian',
                color: scheme.primaryContainer,
              ),
              const HeroMetric(
                icon: Icons.delivery_dining,
                label: 'Kirim',
                value: '25m+',
                color: Color(0xFFFFEDD5),
              ),
              HeroMetric(
                icon: Icons.shopping_cart_outlined,
                label: 'Keranjang',
                value: '$cartCount item',
                color: const Color(0xFFE0F2FE),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HeroMetric extends StatelessWidget {
  const HeroMetric({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 110),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelSmall),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
