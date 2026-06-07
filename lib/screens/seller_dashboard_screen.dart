import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_card.dart';
import '../widgets/stock_widgets.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  bool _contentReady = false;

  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final user = context.watch<AuthProvider>().user;
    final vendor = market.vendorForSeller(user);
    final sellerOrders = market.ordersForSeller(user);
    final sellerProducts = market.productsForSeller(user);
    final revenue = sellerOrders.fold<int>(0, (total, order) {
      final orderTotal = order.items
          .where(
            (item) =>
                item.vendorId == vendor.id || item.vendorName == vendor.name,
          )
          .fold<int>(0, (subtotal, item) => subtotal + item.total);
      return total + orderTotal;
    });
    final lowStock = sellerProducts
        .where((product) => product.stockKg <= 10)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SellerHero(
          vendorName: vendor.name,
          marketName: vendor.market,
          onOpenStock: () =>
              context.read<MarketplaceProvider>().setSelectedIndex(1),
        ),
        const SizedBox(height: 14),
        NoticeBanner(message: market.notice, connected: market.isUsingRemote),
        const SizedBox(height: 14),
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
          InfoGrid(
            items: [
              InfoItem(
                icon: Icons.payments_outlined,
                label: 'Omzet tercatat',
                value: rupiah(revenue),
              ),
              InfoItem(
                icon: Icons.receipt_long_outlined,
                label: 'Pesanan online',
                value: '${sellerOrders.length} order',
              ),
              InfoItem(
                icon: Icons.inventory_2_outlined,
                label: 'Produk aktif',
                value: '${sellerProducts.length} buah',
              ),
              const InfoItem(
                icon: Icons.groups_outlined,
                label: 'Jangkauan',
                value: 'Indramayu',
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Stok perlu dicek',
            actionLabel: 'Supply side',
          ),
          const SizedBox(height: 10),
          if (lowStock.isEmpty)
            const EmptyState(
              icon: Icons.verified_outlined,
              title: 'Stok aman',
              message: 'Semua produk masih tersedia untuk pemesanan online.',
            )
          else
            ...lowStock.map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LowStockTile(product: product),
              ),
            ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Pesanan terbaru', actionLabel: 'B2C'),
          const SizedBox(height: 10),
          ...sellerOrders
              .take(3)
              .map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OrderCard(
                    order: order,
                    isSeller: true,
                    vendorId: vendor.id,
                    vendorName: vendor.name,
                    onConfirm: order.canBeConfirmed
                        ? () => context
                              .read<MarketplaceProvider>()
                              .confirmOrder(order)
                        : null,
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

class SellerHero extends StatelessWidget {
  const SellerHero({
    super.key,
    required this.vendorName,
    required this.marketName,
    required this.onOpenStock,
  });

  final String vendorName;
  final String marketName;
  final VoidCallback onOpenStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0F766E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.store, color: Color(0xFF9A3412)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendorName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$marketName - kelola stok harian, terima pesanan online, dan jangkau pembeli sekitar Indramayu.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFACC15),
              foregroundColor: const Color(0xFF1F2937),
            ),
            onPressed: onOpenStock,
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Kelola Stok'),
          ),
        ],
      ),
    );
  }
}
