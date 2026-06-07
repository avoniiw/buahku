import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_widgets.dart';

class VendorProductsScreen extends StatelessWidget {
  const VendorProductsScreen({super.key, required this.vendor});

  final Vendor vendor;

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final products = market.productsForVendor(vendor);

    return Scaffold(
      appBar: AppBar(title: Text(vendor.name)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverList.list(
              children: [
                VendorDetailHeader(
                  vendor: vendor,
                  productCount: products.length,
                ),
                const SizedBox(height: 14),
                SectionHeader(
                  title: 'Pilih buah',
                  actionLabel: '${products.length} produk',
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          if (products.isEmpty)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Produk toko belum tersedia',
                  message: 'Produk dari lapak ini belum ada di database.',
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      height: 178,
                      child: ProductCard(
                        product: product,
                        onAdd: () => _showSnack(
                          context,
                          context.read<MarketplaceProvider>().addProductToCart(
                            product,
                          ),
                        ),
                        onOpen: () => _openProductSheet(context, product),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _openProductSheet(BuildContext context, FruitProduct product) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ProductDetailSheet(
          product: product,
          onAdd: (selectedProduct, quantity) {
            final message = context
                .read<MarketplaceProvider>()
                .addProductToCart(selectedProduct, quantity);
            _showSnack(context, message);
          },
          onCheckout: (selectedProduct, quantity) {
            context.read<MarketplaceProvider>()
              ..addProductToCart(selectedProduct, quantity)
              ..setSelectedIndex(1);
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class VendorDetailHeader extends StatelessWidget {
  const VendorDetailHeader({
    super.key,
    required this.vendor,
    required this.productCount,
  });

  final Vendor vendor;
  final int productCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                width: 56,
                height: 56,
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
                      vendor.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${vendor.market} - ${vendor.deliveryEta}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.star,
                label: vendor.ratingCount == 0
                    ? 'Belum ada rating'
                    : '${vendor.rating.toStringAsFixed(1)} (${vendor.ratingCount})',
              ),
              _InfoChip(
                icon: Icons.near_me_outlined,
                label: '${vendor.distanceKm.toStringAsFixed(1)} km',
              ),
              _InfoChip(
                icon: Icons.inventory_2_outlined,
                label: '$productCount produk',
              ),
            ],
          ),
          if (vendor.story.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              vendor.story,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF1F7A3B)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
